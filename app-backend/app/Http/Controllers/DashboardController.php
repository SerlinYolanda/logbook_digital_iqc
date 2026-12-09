<?php

namespace App\Http\Controllers;

use App\Models\Logbook;
use App\Models\Receiving;
use App\Models\Part;
use App\Models\PartParameter;
use App\Models\Supplier;
use App\Models\Defect;
use App\Models\DefectCategory;
use App\Models\User;
use App\Models\AuditTrail;
use Illuminate\Support\Facades\DB;
use Carbon\Carbon;

class DashboardController extends Controller
{
    /**
     * UC-11: Role-Specific Adaptive Dashboard (Segregation of Duties)
     */
    public function index()
    {
        $user = auth()->user();

        // 1. Common Inbound & Quality KPI Stats
        $totalInbound = Receiving::count();
        $waitingQueue = Receiving::where('status_antrean', 'menunggu_inspeksi')->count();
        $inProgress = Receiving::where('status_antrean', 'dalam_inspeksi')->count();
        $completedInboundCount = Receiving::where('status_antrean', 'selesai')->count();

        $totalLogbooks = Logbook::count();
        $acceptedCount = Logbook::where('status', 'accept')->count();
        $mrbPendingCount = Logbook::where('status', 'menunggu_penetapan')->count();
        $revisionsCount = Logbook::where('status', 'perlu_revisi')->count();
        $rejectedCount = Logbook::whereIn('status', ['return_to_vendor', 'scrap', 'rework'])->count();

        $passRate = $totalLogbooks > 0 ? round(($acceptedCount / $totalLogbooks) * 100, 1) : 100.0;

        // 2. Queue Aging Breakdown
        $normalAgingCount = Receiving::where('status_antrean', 'menunggu_inspeksi')
            ->where('tanggal_terima', '>', now()->subHours(12))
            ->count();
        $prioritasAgingCount = Receiving::where('status_antrean', 'menunggu_inspeksi')
            ->whereBetween('tanggal_terima', [now()->subHours(24), now()->subHours(12)])
            ->count();
        $overdueAgingCount = Receiving::where('status_antrean', 'menunggu_inspeksi')
            ->where('tanggal_terima', '<=', now()->subHours(24))
            ->count();

        // 3. Pareto Chart Data (Supervisor Only)
        $paretoLabels = [];
        $paretoBarData = [];
        $paretoLineData = [];
        if ($user->isSupervisor()) {
            $defectsByCategory = Defect::select('defect_category_id', DB::raw('SUM(qty_defect) as total_qty'))
                ->groupBy('defect_category_id')
                ->orderBy('total_qty', 'desc')
                ->with('defectCategory')
                ->get();

            $totalDefectQty = $defectsByCategory->sum('total_qty');
            $runningSum = 0;

            foreach ($defectsByCategory as $item) {
                $catName = $item->defectCategory->nama_defect ?? 'Other';
                $qty = (int) $item->total_qty;
                $runningSum += $qty;
                $cumPct = $totalDefectQty > 0 ? round(($runningSum / $totalDefectQty) * 100, 1) : 0;

                $paretoLabels[] = $catName;
                $paretoBarData[] = $qty;
                $paretoLineData[] = $cumPct;
            }
        }

        // 4. Material Flow & Throughput (Logistics & Supervisor)
        $flowDates = [];
        $flowInboundLots = [];
        $flowInboundQty = [];
        $flowOutboundLots = [];
        $flowOutboundQty = [];
        $flowBacklogLots = [];
        $trendDates = [];
        $trendAccepted = [];
        $trendRejected = [];

        if ($user->isMasterData() || $user->isSupervisor()) {
            for ($i = 6; $i >= 0; $i--) {
                $date = Carbon::today()->subDays($i);
                $flowDates[] = $date->format('d M');

                $inLots = Receiving::whereDate('tanggal_terima', $date)->count();
                $inQty = (int) Receiving::whereDate('tanggal_terima', $date)->sum('qty_datang');

                $outLots = Logbook::whereDate('tanggal_inspeksi', $date)
                    ->whereIn('status', ['accept', 'return_to_vendor', 'scrap', 'rework'])
                    ->count();

                $outQty = (int) Receiving::whereHas('logbooks', function ($q) use ($date) {
                    $q->whereDate('tanggal_inspeksi', $date)
                      ->whereIn('status', ['accept', 'return_to_vendor', 'scrap', 'rework']);
                })->sum('qty_datang');

                $backlog = Receiving::whereDate('tanggal_terima', '<=', $date)
                    ->where(function ($q) use ($date) {
                        $q->where('status_antrean', '!=', 'selesai')
                          ->orWhereDoesntHave('logbooks')
                          ->orWhereHas('logbooks', function ($lq) use ($date) {
                              $lq->whereDate('tanggal_inspeksi', '>', $date)
                                 ->orWhere('status', 'menunggu_penetapan');
                          });
                    })->count();

                $flowInboundLots[] = $inLots;
                $flowInboundQty[] = $inQty;
                $flowOutboundLots[] = $outLots;
                $flowOutboundQty[] = $outQty;
                $flowBacklogLots[] = $backlog;

                if ($user->isSupervisor()) {
                    $trendAccepted[] = Logbook::whereDate('tanggal_inspeksi', $date)
                        ->where('status', 'accept')
                        ->count();
                    $trendRejected[] = Logbook::whereDate('tanggal_inspeksi', $date)
                        ->whereIn('status', ['return_to_vendor', 'scrap', 'rework', 'menunggu_penetapan'])
                        ->count();
                }
            }
            $trendDates = $flowDates;
        }

        $sumInboundLots = array_sum($flowInboundLots);
        $sumOutboundLots = array_sum($flowOutboundLots);
        $sumInboundQty = array_sum($flowInboundQty);
        $sumOutboundQty = array_sum($flowOutboundQty);
        $flowClearanceRate = $sumInboundLots > 0 ? round(($sumOutboundLots / $sumInboundLots) * 100, 1) : 100.0;

        $statusBreakdown = [
            'released' => $acceptedCount,
            'in_inspection' => Receiving::where('status_antrean', 'dalam_inspeksi')
                ->whereDoesntHave('logbooks', fn($q) => $q->where('status', 'menunggu_penetapan'))
                ->count(),
            'waiting' => $waitingQueue,
            'mrb_hold' => $mrbPendingCount,
            'rejected' => $rejectedCount,
        ];

        // 5. Supervisor: 3-Commodity Workload & MRB Review Queue
        $commodityStats = [];
        $urgentMrbQueue = collect();
        if ($user->isSupervisor()) {
            $commodities = [
                'ee_part' => 'EE Part',
                'automotive' => 'Automotive',
                'wire_harness' => 'Wire Harness',
            ];
            foreach ($commodities as $key => $label) {
                $inboundComm = Receiving::whereHas('part', fn($q) => $q->where('kategori_komoditas', $key))->count();
                $completedComm = Logbook::whereHas('receiving.part', fn($q) => $q->where('kategori_komoditas', $key))
                    ->whereIn('status', ['accept', 'return_to_vendor', 'scrap', 'rework'])->count();
                $waitingComm = Receiving::where('status_antrean', '!=', 'selesai')
                    ->whereHas('part', fn($q) => $q->where('kategori_komoditas', $key))->count();
                $totalLogbookComm = Logbook::whereHas('receiving.part', fn($q) => $q->where('kategori_komoditas', $key))->count();
                $accComm = Logbook::where('status', 'accept')
                    ->whereHas('receiving.part', fn($q) => $q->where('kategori_komoditas', $key))->count();

                $commodityStats[] = [
                    'key' => $key,
                    'label' => $label,
                    'inbound' => $inboundComm,
                    'completed' => $completedComm,
                    'waiting' => $waitingComm,
                    'total' => $totalLogbookComm,
                    'accepted' => $accComm,
                    'pass_rate' => $totalLogbookComm > 0 ? round(($accComm / $totalLogbookComm) * 100, 1) : 100.0,
                ];
            }

            $urgentMrbQueue = Logbook::with(['receiving.supplier', 'receiving.part', 'inspector', 'nestProcess'])
                ->whereIn('status', ['menunggu_penetapan', 'perlu_revisi'])
                ->orderByRaw("CASE WHEN status = 'menunggu_penetapan' THEN 1 ELSE 2 END")
                ->orderBy('tanggal_inspeksi', 'desc')
                ->take(8)
                ->get();
        }

        // 6. Master Data / Logistics: Catalog Metrics & Dock Arrivals
        $totalPartsCount = 0;
        $totalParametersCount = 0;
        $activeSuppliersCount = 0;
        $totalDefectCategoriesCount = 0;
        $recentReceivings = collect();
        if ($user->isMasterData()) {
            $totalPartsCount = Part::count();
            $totalParametersCount = PartParameter::count();
            $activeSuppliersCount = Supplier::where('status_aktif', true)->count();
            $totalDefectCategoriesCount = DefectCategory::count();
            $recentReceivings = Receiving::with(['supplier', 'part'])
                ->orderByRaw("CASE WHEN status_antrean = 'menunggu_inspeksi' THEN 1 WHEN status_antrean = 'dalam_inspeksi' THEN 2 ELSE 3 END")
                ->orderBy('tanggal_terima', 'desc')
                ->take(8)
                ->get();
        }

        // 7. Inspector: Strictly Commodity-Scoped Metrics, Queue & History
        $inspectorComm = $user->getInspectorCommodity();
        $myCommWaiting = 0;
        $myCommInProgress = 0;
        $myCommTotalLogbooks = 0;
        $myCommAccepted = 0;
        $myCommPassRate = 100.0;
        $myCommPendingMrb = 0;
        $myCommOverdue = 0;
        $myCommPriority = 0;
        $myCommNormal = 0;
        $myRevisionQueue = collect();
        $incomingBacklogQueue = collect();
        $myRecentLogbooks = collect();

        if ($user->isInspector()) {
            $commFilter = function ($q) use ($inspectorComm) {
                if ($inspectorComm) {
                    $q->where('kategori_komoditas', $inspectorComm);
                }
            };

            $myCommWaiting = Receiving::where('status_antrean', 'menunggu_inspeksi')
                ->whereHas('part', $commFilter)->count();
            $myCommInProgress = Receiving::where('status_antrean', 'dalam_inspeksi')
                ->whereHas('part', $commFilter)->count();

            $myCommTotalLogbooks = Logbook::whereHas('receiving.part', $commFilter)->count();
            $myCommAccepted = Logbook::where('status', 'accept')
                ->whereHas('receiving.part', $commFilter)->count();
            $myCommPassRate = $myCommTotalLogbooks > 0 ? round(($myCommAccepted / $myCommTotalLogbooks) * 100, 1) : 100.0;
            $myCommPendingMrb = Logbook::where('status', 'menunggu_penetapan')
                ->whereHas('receiving.part', $commFilter)->count();

            $myCommNormal = Receiving::where('status_antrean', 'menunggu_inspeksi')
                ->whereHas('part', $commFilter)
                ->where('tanggal_terima', '>', now()->subHours(12))->count();
            $myCommPriority = Receiving::where('status_antrean', 'menunggu_inspeksi')
                ->whereHas('part', $commFilter)
                ->whereBetween('tanggal_terima', [now()->subHours(24), now()->subHours(12)])->count();
            $myCommOverdue = Receiving::where('status_antrean', 'menunggu_inspeksi')
                ->whereHas('part', $commFilter)
                ->where('tanggal_terima', '<=', now()->subHours(24))->count();

            $myRevisionQueue = Logbook::with(['receiving.part', 'receiving.supplier', 'latestMrbDisposition'])
                ->whereHas('receiving.part', $commFilter)
                ->where('status', 'perlu_revisi')
                ->get();

            $incomingBacklogQueue = Receiving::with(['supplier', 'part', 'logbooks'])
                ->where('status_antrean', 'menunggu_inspeksi')
                ->whereHas('part', $commFilter)
                ->orderBy('tanggal_terima', 'asc')
                ->take(6)
                ->get();

            $myRecentLogbooks = Logbook::with(['receiving.part', 'receiving.supplier'])
                ->whereHas('receiving.part', $commFilter)
                ->orderBy('tanggal_inspeksi', 'desc')
                ->take(6)
                ->get();
        }

        // 8. System Administrator: IT Governance, Account & Security Audit Metrics ONLY
        $totalUsersCount = 0;
        $activeUsersCount = 0;
        $inactiveUsersCount = 0;
        $rolesDistribution = [];
        $totalAuditsCount = 0;
        $todayAuditsCount = 0;
        $pokaYokeBlocksCount = 0;
        $recentAudits = collect();

        if ($user->isAdmin()) {
            $totalUsersCount = User::count();
            $activeUsersCount = User::where('status_aktif', true)->count();
            $inactiveUsersCount = $totalUsersCount - $activeUsersCount;

            $rolesDistribution = [
                ['label' => 'System Administrator', 'role' => 'admin', 'count' => User::where('role', 'admin')->count(), 'badge' => 'bg-indigo-50 text-indigo-700 border-indigo-200'],
                ['label' => 'Master Data / Logistics', 'role' => 'master_data', 'count' => User::where('role', 'master_data')->count(), 'badge' => 'bg-blue-50 text-blue-700 border-blue-200'],
                ['label' => 'IQC Supervisor', 'role' => 'supervisor', 'count' => User::where('role', 'supervisor')->count(), 'badge' => 'bg-amber-50 text-amber-700 border-amber-200'],
                ['label' => 'EE Part Inspector', 'role' => 'inspector_ee', 'count' => User::where('role', 'inspector_ee')->count(), 'badge' => 'bg-emerald-50 text-emerald-700 border-emerald-200'],
                ['label' => 'Automotive Inspector', 'role' => 'inspector_automotive', 'count' => User::where('role', 'inspector_automotive')->count(), 'badge' => 'bg-teal-50 text-teal-700 border-teal-200'],
                ['label' => 'Wire Harness Inspector', 'role' => 'inspector_wire_harness', 'count' => User::where('role', 'inspector_wire_harness')->count(), 'badge' => 'bg-purple-50 text-purple-700 border-purple-200'],
            ];

            $totalAuditsCount = AuditTrail::count();
            $todayAuditsCount = AuditTrail::whereDate('waktu', Carbon::today())->count();
            $pokaYokeBlocksCount = AuditTrail::whereIn('aksi', ['POKA_YOKE_REJECTED', 'ROLE_ACCESS_DENIED'])->count();

            $recentAudits = AuditTrail::with('user')
                ->orderBy('waktu', 'desc')
                ->take(10)
                ->get();
        }

        return view('dashboard.index', compact(
            'user',
            'totalInbound',
            'waitingQueue',
            'inProgress',
            'completedInboundCount',
            'totalLogbooks',
            'acceptedCount',
            'mrbPendingCount',
            'revisionsCount',
            'rejectedCount',
            'passRate',
            'normalAgingCount',
            'prioritasAgingCount',
            'overdueAgingCount',
            'paretoLabels',
            'paretoBarData',
            'paretoLineData',
            'flowDates',
            'flowInboundLots',
            'flowInboundQty',
            'flowOutboundLots',
            'flowOutboundQty',
            'flowBacklogLots',
            'sumInboundLots',
            'sumOutboundLots',
            'sumInboundQty',
            'sumOutboundQty',
            'flowClearanceRate',
            'statusBreakdown',
            'trendDates',
            'trendAccepted',
            'trendRejected',
            'commodityStats',
            'urgentMrbQueue',
            'totalPartsCount',
            'totalParametersCount',
            'activeSuppliersCount',
            'totalDefectCategoriesCount',
            'recentReceivings',
            'inspectorComm',
            'myCommWaiting',
            'myCommInProgress',
            'myCommTotalLogbooks',
            'myCommAccepted',
            'myCommPassRate',
            'myCommPendingMrb',
            'myCommOverdue',
            'myCommPriority',
            'myCommNormal',
            'myRevisionQueue',
            'incomingBacklogQueue',
            'myRecentLogbooks',
            'totalUsersCount',
            'activeUsersCount',
            'inactiveUsersCount',
            'rolesDistribution',
            'totalAuditsCount',
            'todayAuditsCount',
            'pokaYokeBlocksCount',
            'recentAudits'
        ));
    }
}
