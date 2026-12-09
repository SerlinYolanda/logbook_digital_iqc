@extends('layouts.app')
@section('title', 'Dashboard - Logbook Digital IQC Portal')
@section('content')
<div class="max-w-7xl mx-auto space-y-6 pb-12">

    {{-- ======================================================================= --}}
    {{-- 1. ROLE: SYSTEM ADMINISTRATOR (IT Governance, Accounts & Audit Trail)   --}}
    {{-- ======================================================================= --}}
    @if($user->isAdmin())
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-3 border-b border-slate-200">
        <div>
            <h1 class="text-xl font-bold text-slate-900 tracking-tight">System Administration & Security Overview</h1>
            <p class="text-xs text-slate-500 mt-0.5">Role-based access governance, user account directory, and immutable audit trail monitoring.</p>
        </div>
        <div class="flex items-center gap-2 flex-wrap">
            <a href="{{ route('admin.users.index') }}" class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold shadow-xs transition">
                <span class="material-symbols-outlined text-[16px]">manage_accounts</span>
                <span>User Accounts</span>
            </a>
            <a href="{{ route('admin.audit-trails.index') }}" class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-slate-800 hover:bg-slate-900 text-white text-xs font-semibold shadow-xs transition">
                <span class="material-symbols-outlined text-[16px]">security</span>
                <span>Audit Trail</span>
            </a>
        </div>
    </div>

    <!-- Admin KPI Cards -->
    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>USER ACCOUNTS</span>
                <span class="material-symbols-outlined text-[18px] text-blue-600">group</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-slate-900 tracking-tight">{{ $totalUsersCount }}</span>
                <span class="text-xs text-slate-500 font-medium">Registered Users</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span class="text-emerald-600 font-semibold">{{ $activeUsersCount }} Active</span>
                <span>{{ $inactiveUsersCount }} Inactive</span>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>RBAC SEGREGATION</span>
                <span class="material-symbols-outlined text-[18px] text-indigo-600">admin_panel_settings</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-indigo-600 tracking-tight">6</span>
                <span class="text-xs text-slate-500 font-medium">Isolated System Roles</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>ISO 27001 SoD</span>
                <span class="text-emerald-700 font-semibold">Enforced</span>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>AUDIT TRAIL LOGS</span>
                <span class="material-symbols-outlined text-[18px] text-emerald-600">receipt_long</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-slate-900 tracking-tight">{{ number_format($totalAuditsCount) }}</span>
                <span class="text-xs text-slate-500 font-medium">Recorded Events</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>Today: <b class="text-slate-800">{{ $todayAuditsCount }}</b></span>
                <span class="text-slate-500">Immutable Log</span>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>POKA-YOKE GUARD</span>
                <span class="material-symbols-outlined text-[18px] text-rose-500">shield_lock</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-rose-600 tracking-tight">{{ $pokaYokeBlocksCount }}</span>
                <span class="text-xs text-slate-500 font-medium">Blocked Violations</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>Cross-Role & Commodity</span>
                <span class="text-emerald-600 font-semibold">Protected</span>
            </div>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <!-- Role Distribution Card -->
        <div class="bg-white rounded-xl p-5 border border-slate-200 shadow-xs flex flex-col justify-between">
            <div>
                <div class="flex items-center justify-between pb-3 border-b border-slate-100">
                    <div>
                        <h3 class="text-sm font-bold text-slate-900">Role Access Distribution</h3>
                        <p class="text-[11px] text-slate-400">Active accounts per segregated role.</p>
                    </div>
                    <a href="{{ route('admin.users.index') }}" class="text-xs font-semibold text-blue-600 hover:text-blue-800">Manage &rarr;</a>
                </div>
                <div class="mt-3 space-y-2.5">
                    @foreach($rolesDistribution as $r)
                    <div class="flex items-center justify-between p-2.5 rounded-lg bg-slate-50 border border-slate-200/70 text-xs">
                        <span class="px-2.5 py-0.5 rounded-full text-[11px] font-bold border {{ $r['badge'] }}">
                            {{ $r['label'] }}
                        </span>
                        <span class="font-mono font-bold text-slate-800">{{ $r['count'] }} user(s)</span>
                    </div>
                    @endforeach
                </div>
            </div>
            <div class="mt-4 pt-3 border-t border-slate-100 text-[11px] text-slate-400 flex justify-between">
                <span>Strict Role Middleware</span>
                <span>Active</span>
            </div>
        </div>

        <!-- Recent Security & Audit Trail Feed -->
        <div class="lg:col-span-2 bg-white rounded-xl p-5 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between pb-3 border-b border-slate-100">
                <div>
                    <h3 class="text-sm font-bold text-slate-900">Recent Security & Audit Trail</h3>
                    <p class="text-[11px] text-slate-400">Latest authentication, configuration, and Poka-Yoke security events.</p>
                </div>
                <a href="{{ route('admin.audit-trails.index') }}" class="text-xs font-semibold text-blue-600 hover:text-blue-800 transition">
                    View All Logs &rarr;
                </a>
            </div>
            <div class="mt-3 overflow-x-auto">
                <table class="w-full text-left text-xs">
                    <thead>
                        <tr class="border-b border-slate-200 text-slate-400 font-bold uppercase tracking-wider text-[10px]">
                            <th class="pb-2.5">Timestamp</th>
                            <th class="pb-2.5">User & IP</th>
                            <th class="pb-2.5">Action</th>
                            <th class="pb-2.5">Target Object</th>
                            <th class="pb-2.5">Details</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-slate-100">
                        @forelse($recentAudits as $audit)
                        <tr class="hover:bg-slate-50/80 transition">
                            <td class="py-2.5 font-mono text-slate-500 whitespace-nowrap text-[11px]">
                                {{ $audit->waktu ? $audit->waktu->format('Y-m-d H:i') : '-' }}
                            </td>
                            <td class="py-2.5">
                                <span class="font-bold text-slate-800">{{ $audit->user->name ?? 'System' }}</span>
                                <span class="block text-[10px] text-slate-400 font-mono">{{ $audit->alamat_ip }}</span>
                            </td>
                            <td class="py-2.5">
                                @if(in_array($audit->aksi, ['POKA_YOKE_REJECTED', 'ROLE_ACCESS_DENIED']))
                                    <span class="px-2 py-0.5 rounded text-[10px] font-bold bg-rose-100 text-rose-700 border border-rose-300">
                                        {{ $audit->aksi }}
                                    </span>
                                @else
                                    <span class="px-2 py-0.5 rounded text-[10px] font-bold bg-slate-100 text-slate-700">
                                        {{ $audit->aksi }}
                                    </span>
                                @endif
                            </td>
                            <td class="py-2.5 text-slate-700 max-w-[160px] truncate">{{ $audit->objek_data }}</td>
                            <td class="py-2.5 text-slate-500 max-w-[200px] truncate">{{ $audit->nilai_sesudah ?? '-' }}</td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="5" class="py-6 text-center text-slate-400">No audit trail records found.</td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    {{-- ======================================================================= --}}
    {{-- 2. ROLE: MASTER DATA / LOGISTICS (Inbound GRN, FIFO Queue & Master Data)--}}
    {{-- ======================================================================= --}}
    @elseif($user->isMasterData())
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-3 border-b border-slate-200">
        <div>
            <h1 class="text-xl font-bold text-slate-900 tracking-tight">Logistics & Master Data Overview</h1>
            <p class="text-xs text-slate-500 mt-0.5">Dock receiving registration (GRN), FIFO queue aging, and master component & supplier catalog.</p>
        </div>
        <div class="flex items-center gap-2 flex-wrap">
            <a href="{{ route('receivings.index') }}" class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold shadow-xs transition">
                <span class="material-symbols-outlined text-[16px]">add_circle</span>
                <span>Register Inbound GRN</span>
            </a>
            <a href="{{ route('master-data.index') }}" class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-slate-800 hover:bg-slate-900 text-white text-xs font-semibold shadow-xs transition">
                <span class="material-symbols-outlined text-[16px]">database</span>
                <span>Manage Master Data</span>
            </a>
        </div>
    </div>

    <!-- Logistics & Master Data KPI Cards -->
    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>INBOUND GRN QUEUE</span>
                <span class="material-symbols-outlined text-[18px] text-blue-600">conveyor_belt</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-slate-900 tracking-tight">{{ $waitingQueue }}</span>
                <span class="text-xs text-slate-500 font-medium">Waiting in Queue</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>Total GRN: <b class="text-slate-800">{{ $totalInbound }}</b></span>
                <span class="text-emerald-600 font-semibold">{{ $completedInboundCount }} Completed</span>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>FIFO QUEUE AGING</span>
                <span class="material-symbols-outlined text-[18px] text-amber-500">schedule</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold {{ $overdueAgingCount > 0 ? 'text-rose-600' : 'text-slate-900' }} tracking-tight">{{ $overdueAgingCount }}</span>
                <span class="text-xs text-slate-500 font-medium">Lots Overdue (&gt;24h)</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>{{ $normalAgingCount }} Normal (&lt;12h)</span>
                <span>{{ $prioritasAgingCount }} Priority</span>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>MASTER PARTS CATALOG</span>
                <span class="material-symbols-outlined text-[18px] text-indigo-600">category</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-indigo-600 tracking-tight">{{ $totalPartsCount }}</span>
                <span class="text-xs text-slate-500 font-medium">Active Parts</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>{{ $totalParametersCount }} Spec Parameters</span>
                <a href="{{ route('master-data.index', ['tab' => 'parts']) }}" class="text-blue-600 font-semibold">Catalog &rarr;</a>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>ACTIVE SUPPLIERS</span>
                <span class="material-symbols-outlined text-[18px] text-emerald-600">store</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-emerald-600 tracking-tight">{{ $activeSuppliersCount }}</span>
                <span class="text-xs text-slate-500 font-medium">Approved Vendors</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>{{ $totalDefectCategoriesCount }} Defect Codes</span>
                <a href="{{ route('master-data.index', ['tab' => 'suppliers']) }}" class="text-blue-600 font-semibold">Vendors &rarr;</a>
            </div>
        </div>
    </div>

    <!-- Material Dock Flow & Status Distribution -->
    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div class="lg:col-span-2 bg-white rounded-xl p-5 border border-slate-200 shadow-xs flex flex-col justify-between">
            <div>
                <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                    <div>
                        <span class="text-xs font-semibold text-slate-500">Period: {{ $flowDates[0] ?? '' }} – {{ end($flowDates) ?: '' }} (Last 7 Days)</span>
                        <h3 class="text-sm font-bold text-slate-900 mt-0.5">Dock Material Flow (Inbound Arrivals vs IQC Cleared vs Backlog)</h3>
                    </div>
                    <div class="flex items-center gap-4 text-xs font-medium text-slate-600">
                        <span class="flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-full bg-indigo-600"></span> Inbound</span>
                        <span class="flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-full bg-emerald-500"></span> Cleared</span>
                        <span class="flex items-center gap-1.5"><span class="w-2.5 h-2.5 rounded-full bg-amber-500"></span> Backlog</span>
                    </div>
                </div>
                <div class="mt-4 relative h-60 w-full">
                    <canvas id="materialFlowChart"></canvas>
                </div>
            </div>
            <div class="mt-4 pt-4 border-t border-slate-100 grid grid-cols-3 gap-3 text-center">
                <div class="bg-slate-50 rounded-lg p-2.5 border border-slate-200/80">
                    <span class="text-[10px] font-bold uppercase text-slate-500 block">7-Day Inbound</span>
                    <span class="text-sm font-bold text-slate-900 font-mono">{{ $sumInboundLots }} Lots</span>
                </div>
                <div class="bg-slate-50 rounded-lg p-2.5 border border-slate-200/80">
                    <span class="text-[10px] font-bold uppercase text-emerald-700 block">7-Day Cleared</span>
                    <span class="text-sm font-bold text-emerald-700 font-mono">{{ $sumOutboundLots }} Lots</span>
                </div>
                <div class="bg-slate-50 rounded-lg p-2.5 border border-slate-200/80">
                    <span class="text-[10px] font-bold uppercase text-blue-700 block">Clearance Ratio</span>
                    <span class="text-sm font-bold text-blue-700 font-mono">{{ $flowClearanceRate }}%</span>
                </div>
            </div>
        </div>

        <div class="bg-white rounded-xl p-5 border border-slate-200 shadow-xs flex flex-col justify-between">
            <div>
                <h3 class="text-sm font-bold text-slate-900">Inbound Lot Status Distribution</h3>
                <div class="mt-4 relative h-48 w-full flex items-center justify-center">
                    <canvas id="statusDonutChart"></canvas>
                    <div class="absolute inset-0 flex items-center justify-center pointer-events-none">
                        <div class="w-20 h-20 rounded-full bg-slate-50 border border-slate-200 flex flex-col items-center justify-center p-2 text-center">
                            <span class="text-xl font-bold text-slate-900 font-mono leading-none">{{ $totalInbound }}</span>
                            <span class="text-[9px] font-semibold uppercase text-slate-400 mt-1">Total GRN</span>
                        </div>
                    </div>
                </div>
                <div class="mt-4 divide-y divide-slate-100 text-xs">
                    <div class="flex items-center justify-between py-2">
                        <span class="flex items-center gap-2 text-slate-700"><span class="w-2 h-2 rounded-full bg-amber-500"></span> Waiting in Queue</span>
                        <span class="font-bold font-mono text-slate-900">{{ $waitingQueue }} Lots</span>
                    </div>
                    <div class="flex items-center justify-between py-2">
                        <span class="flex items-center gap-2 text-slate-700"><span class="w-2 h-2 rounded-full bg-blue-500"></span> Under Inspection</span>
                        <span class="font-bold font-mono text-slate-900">{{ $inProgress }} Lots</span>
                    </div>
                    <div class="flex items-center justify-between py-2">
                        <span class="flex items-center gap-2 text-slate-700"><span class="w-2 h-2 rounded-full bg-emerald-500"></span> QC Completed</span>
                        <span class="font-bold font-mono text-slate-900">{{ $completedInboundCount }} Lots</span>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Latest Inbound GRN Records -->
    <div class="bg-white rounded-xl p-5 border border-slate-200 shadow-xs">
        <div class="flex items-center justify-between pb-3 border-b border-slate-100">
            <div>
                <h3 class="text-sm font-bold text-slate-900">Recent Inbound GRN Registry</h3>
                <p class="text-[11px] text-slate-400">Latest dock arrivals and current queue progression.</p>
            </div>
            <a href="{{ route('receivings.index') }}" class="text-xs font-semibold text-blue-600 hover:text-blue-800">View Full GRN Queue &rarr;</a>
        </div>
        <div class="mt-3 overflow-x-auto">
            <table class="w-full text-left text-xs">
                <thead>
                    <tr class="border-b border-slate-200 text-slate-400 font-semibold uppercase tracking-wider text-[10px]">
                        <th class="pb-2.5">IQA GRN / Lot</th>
                        <th class="pb-2.5">Component & Commodity</th>
                        <th class="pb-2.5">Supplier</th>
                        <th class="pb-2.5 text-right">Inbound Qty</th>
                        <th class="pb-2.5">Queue Status</th>
                        <th class="pb-2.5 text-right">Traceability</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-slate-100">
                    @forelse($recentReceivings as $rcv)
                    <tr class="hover:bg-slate-50 transition">
                        <td class="py-2.5 font-mono font-semibold text-blue-600">
                            {{ $rcv->no_grn_iqa }}
                            <span class="block text-[10px] text-slate-400 font-normal">Lot: {{ $rcv->no_lot }}</span>
                        </td>
                        <td class="py-2.5">
                            <div class="font-semibold text-slate-800">{{ $rcv->part->kode_part ?? '-' }}</div>
                            <div class="text-[10px] text-slate-400">{{ $rcv->part->komoditas_label ?? '-' }}</div>
                        </td>
                        <td class="py-2.5 text-slate-700">{{ $rcv->supplier->nama_supplier ?? '-' }}</td>
                        <td class="py-2.5 text-right font-mono font-semibold text-slate-800">{{ number_format($rcv->qty_datang) }} pcs</td>
                        <td class="py-2.5">
                            <span class="px-2.5 py-0.5 rounded-md text-[11px] font-medium border
                                @if($rcv->status_antrean === 'selesai') bg-emerald-50 text-emerald-700 border-emerald-200
                                @elseif($rcv->status_antrean === 'dalam_inspeksi') bg-blue-50 text-blue-700 border-blue-200
                                @else bg-amber-50 text-amber-700 border-amber-200 @endif">
                                {{ $rcv->queue_status_label }}
                            </span>
                        </td>
                        <td class="py-2.5 text-right">
                            <a href="{{ route('traceability.show', $rcv->id) }}" class="px-2.5 py-1 rounded-md bg-slate-100 hover:bg-slate-200 text-slate-700 font-medium text-[11px] transition">
                                Trace &rarr;
                            </a>
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="6" class="py-6 text-center text-slate-400">No inbound GRN records registered yet.</td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>

    {{-- ======================================================================= --}}
    {{-- 3. ROLE: IQC INSPECTOR (Strictly Scoped to Assigned Commodity)          --}}
    {{-- ======================================================================= --}}
    @elseif($user->isInspector())
    @php
        $commName = match($inspectorComm) {
            'ee_part' => 'EE Part',
            'automotive' => 'Automotive',
            'wire_harness' => 'Wire Harness',
            default => 'All Commodities',
        };
    @endphp
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-3 border-b border-slate-200">
        <div>
            <h1 class="text-xl font-bold text-slate-900 tracking-tight">{{ $user->role_label }} Workspace</h1>
            <p class="text-xs text-slate-500 mt-0.5">Dedicated quality inspection queue, barcode lot scanner, and logbook history for <b>{{ $commName }}</b> commodity.</p>
        </div>
        <div class="flex items-center gap-2 flex-wrap">
            <a href="{{ route('logbooks.create') }}" class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold shadow-xs transition">
                <span class="material-symbols-outlined text-[16px]">add_task</span>
                <span>Start Inspection</span>
            </a>
            <a href="{{ route('instruments.index') }}" class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-white hover:bg-slate-50 text-slate-700 border border-slate-200 text-xs font-semibold transition">
                <span class="material-symbols-outlined text-[16px]">speed</span>
                <span>Verify Instruments</span>
            </a>
        </div>
    </div>

    @if($myRevisionQueue->count() > 0)
    <div class="p-3.5 rounded-xl bg-amber-50 border border-amber-200 text-amber-900 flex items-center justify-between gap-4 text-xs">
        <div class="flex items-center gap-2.5">
            <span class="material-symbols-outlined text-[20px] text-amber-600">warning</span>
            <span><b>Revision Requested:</b> You have {{ $myRevisionQueue->count() }} {{ $commName }} logbook(s) returned by Supervisor for data revision.</span>
        </div>
        <a href="{{ route('logbooks.edit', $myRevisionQueue->first()->id) }}" class="px-3 py-1.5 rounded-lg bg-amber-600 hover:bg-amber-700 text-white font-semibold transition shrink-0">
            Revise Now &rarr;
        </a>
    </div>
    @endif

    <!-- Quick Lot Barcode Scanner -->
    <div class="bg-slate-900 rounded-xl p-5 text-white border border-slate-800 shadow-md flex flex-col lg:flex-row lg:items-center justify-between gap-5">
        <div class="flex items-center gap-4">
            <div class="w-12 h-12 rounded-xl bg-blue-600 flex items-center justify-center text-white shrink-0 shadow-sm">
                <span class="material-symbols-outlined text-[24px]">qr_code_scanner</span>
            </div>
            <div>
                <h3 class="text-sm font-bold text-white tracking-wide uppercase">Quick Lot Barcode Scanner ({{ $commName }})</h3>
                <p class="text-xs text-slate-400 mt-0.5">Scan physical barcode or enter IQA GRN / Lot number. Poka-Yoke automatically blocks non-{{ $commName }} lots.</p>
            </div>
        </div>
        <form action="{{ route('logbooks.scan') }}" method="GET" class="flex items-center gap-3 w-full lg:w-auto lg:min-w-[480px]">
            <div class="relative flex-1">
                <span class="absolute left-3.5 top-1/2 -translate-y-1/2 material-symbols-outlined text-slate-400 text-[20px]">barcode_scanner</span>
                <input type="text" name="code" required autofocus
                    placeholder="Scan barcode or type GRN / Lot..."
                    class="w-full pl-11 pr-4 py-3 text-sm font-mono rounded-lg bg-slate-800 border-slate-700 text-white placeholder:text-slate-400 focus:ring-2 focus:ring-blue-500 focus:border-blue-500 transition">
            </div>
            <button type="submit" class="px-6 py-3 rounded-lg bg-blue-600 hover:bg-blue-500 text-white font-bold text-sm transition shrink-0 flex items-center gap-2 cursor-pointer">
                <span>Inspect</span>
                <span class="material-symbols-outlined text-[16px]">arrow_forward</span>
            </button>
        </form>
    </div>

    <!-- Commodity-Scoped KPI Cards -->
    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold uppercase">
                <span>{{ $commName }} QUEUE</span>
                <span class="material-symbols-outlined text-[18px] text-blue-600">conveyor_belt</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-slate-900 tracking-tight">{{ $myCommWaiting }}</span>
                <span class="text-xs text-slate-500 font-medium">Awaiting Inspection</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>WIP: <b class="text-blue-600">{{ $myCommInProgress }}</b></span>
                <a href="{{ route('logbooks.create') }}" class="text-blue-600 font-semibold">Open Queue &rarr;</a>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold uppercase">
                <span>{{ $commName }} PASSED</span>
                <span class="material-symbols-outlined text-[18px] text-emerald-600">verified</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-emerald-600 tracking-tight">{{ $myCommAccepted }}</span>
                <span class="text-xs text-slate-500 font-medium">Accepted Lots</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>Pass Rate: <b class="text-emerald-700">{{ $myCommPassRate }}%</b></span>
                <span>Total: <b class="text-slate-800">{{ $myCommTotalLogbooks }}</b></span>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold uppercase">
                <span>REVISIONS & MRB HOLD</span>
                <span class="material-symbols-outlined text-[18px] text-amber-500">edit_note</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-amber-600 tracking-tight">{{ $myRevisionQueue->count() }}</span>
                <span class="text-xs text-slate-500 font-medium">Needs Revision</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>Pending MRB: <b class="text-slate-800">{{ $myCommPendingMrb }}</b></span>
                <a href="{{ route('logbooks.index') }}" class="text-blue-600 font-semibold">History &rarr;</a>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold uppercase">
                <span>QUEUE SLA AGING</span>
                <span class="material-symbols-outlined text-[18px] text-slate-400">schedule</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold {{ $myCommOverdue > 0 ? 'text-rose-600' : 'text-slate-900' }} tracking-tight">{{ $myCommOverdue }}</span>
                <span class="text-xs text-slate-500 font-medium">Overdue (&gt;24h)</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>{{ $myCommNormal }} Normal</span>
                <span>{{ $myCommPriority }} Priority</span>
            </div>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <!-- Ready for Inspection Queue (Commodity Scoped) -->
        <div class="bg-white rounded-xl p-5 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between pb-3 border-b border-slate-100">
                <div>
                    <h3 class="text-sm font-bold text-slate-900">{{ $commName }} Queue — Ready for Inspection</h3>
                    <p class="text-[11px] text-slate-400">FIFO inbound lots assigned to your commodity specialization.</p>
                </div>
                <a href="{{ route('logbooks.create') }}" class="text-xs font-semibold text-blue-600 hover:text-blue-800">All Queue &rarr;</a>
            </div>
            <div class="mt-3 overflow-x-auto">
                <table class="w-full text-left text-xs">
                    <thead>
                        <tr class="border-b border-slate-200 text-slate-400 font-semibold uppercase text-[10px]">
                            <th class="pb-2">GRN / Lot</th>
                            <th class="pb-2">Component</th>
                            <th class="pb-2 text-right">Qty</th>
                            <th class="pb-2 text-right">Action</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-slate-100">
                        @forelse($incomingBacklogQueue as $rcv)
                        <tr class="hover:bg-slate-50 transition">
                            <td class="py-2.5 font-mono font-semibold text-blue-600">
                                {{ $rcv->no_grn_iqa }}
                                <span class="block text-[10px] text-slate-400 font-normal">Lot: {{ $rcv->no_lot }}</span>
                            </td>
                            <td class="py-2.5">
                                <div class="font-semibold text-slate-800">{{ $rcv->part->kode_part ?? '-' }}</div>
                                <div class="text-[10px] text-slate-400 truncate max-w-[160px]">{{ $rcv->part->nama_part ?? '-' }}</div>
                            </td>
                            <td class="py-2.5 text-right font-mono font-semibold text-slate-800">{{ number_format($rcv->qty_datang) }}</td>
                            <td class="py-2.5 text-right">
                                <a href="{{ route('logbooks.create', ['receiving_id' => $rcv->id]) }}" class="inline-flex items-center gap-1 px-2.5 py-1 rounded-md bg-blue-600 hover:bg-blue-700 text-white font-medium text-[11px] transition">
                                    <span>Inspect</span>
                                </a>
                            </td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="4" class="py-8 text-center text-slate-400 text-xs">
                                No pending {{ $commName }} lots waiting in queue.
                            </td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>

        <!-- Recent Logbooks for This Commodity -->
        <div class="bg-white rounded-xl p-5 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between pb-3 border-b border-slate-100">
                <div>
                    <h3 class="text-sm font-bold text-slate-900">Recent {{ $commName }} Inspection Logbooks</h3>
                    <p class="text-[11px] text-slate-400">Latest inspection sheets recorded for your commodity.</p>
                </div>
                <a href="{{ route('logbooks.index') }}" class="text-xs font-semibold text-blue-600 hover:text-blue-800">View Archive &rarr;</a>
            </div>
            <div class="mt-3 overflow-x-auto">
                <table class="w-full text-left text-xs">
                    <thead>
                        <tr class="border-b border-slate-200 text-slate-400 font-semibold uppercase text-[10px]">
                            <th class="pb-2">GRN / Lot</th>
                            <th class="pb-2">Component</th>
                            <th class="pb-2">Status</th>
                            <th class="pb-2 text-right">Action</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-slate-100">
                        @forelse($myRecentLogbooks as $lb)
                        <tr class="hover:bg-slate-50 transition">
                            <td class="py-2.5 font-mono font-semibold text-blue-600">
                                {{ $lb->receiving->no_grn_iqa ?? '-' }}
                                <span class="block text-[10px] text-slate-400 font-normal">Lot: {{ $lb->receiving->no_lot ?? '-' }}</span>
                            </td>
                            <td class="py-2.5">
                                <div class="font-semibold text-slate-800">{{ $lb->receiving->part->kode_part ?? '-' }}</div>
                                <div class="text-[10px] text-slate-400">{{ $lb->tanggal_inspeksi ? $lb->tanggal_inspeksi->format('d M Y') : '-' }}</div>
                            </td>
                            <td class="py-2.5">
                                <span class="px-2 py-0.5 rounded-full text-[10px] font-bold border {{ $lb->status_badge_class }}">
                                    {{ $lb->status_label }}
                                </span>
                            </td>
                            <td class="py-2.5 text-right">
                                @if($lb->status === 'perlu_revisi')
                                    <a href="{{ route('logbooks.edit', $lb->id) }}" class="px-2.5 py-1 rounded-md bg-amber-500 hover:bg-amber-600 text-white font-semibold text-[11px] transition">Revise</a>
                                @else
                                    <a href="{{ route('logbooks.show', $lb->id) }}" class="px-2.5 py-1 rounded-md bg-slate-100 hover:bg-slate-200 text-slate-700 font-medium text-[11px] transition">View</a>
                                @endif
                            </td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="4" class="py-8 text-center text-slate-400 text-xs">No inspection logbooks recorded yet.</td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    {{-- ======================================================================= --}}
    {{-- 4. ROLE: IQC SUPERVISOR (MRB Disposition, Pareto Analytics & Oversight) --}}
    {{-- ======================================================================= --}}
    @else
    <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-4 pb-3 border-b border-slate-200">
        <div>
            <h1 class="text-xl font-bold text-slate-900 tracking-tight">IQC Supervision & MRB Control Dashboard</h1>
            <p class="text-xs text-slate-500 mt-0.5">Cross-commodity quality yield, Defect Pareto 80/20 analytics, and Material Review Board (MRB) disposition control.</p>
        </div>
        <div class="flex items-center gap-2 flex-wrap">
            <a href="{{ route('supervisor.mrb.index') }}" class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-amber-600 hover:bg-amber-700 text-white text-xs font-semibold shadow-xs transition">
                <span class="material-symbols-outlined text-[16px]">gavel</span>
                <span>Review MRB ({{ $mrbPendingCount }})</span>
            </a>
            <a href="{{ route('reports.index') }}" class="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-lg bg-slate-800 hover:bg-slate-900 text-white text-xs font-semibold shadow-xs transition">
                <span class="material-symbols-outlined text-[16px]">bar_chart</span>
                <span>Summary Reports</span>
            </a>
        </div>
    </div>

    <!-- Supervisor KPI Cards -->
    <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>MRB & NEST ESCALATION</span>
                <span class="material-symbols-outlined text-[18px] text-amber-500">gavel</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-amber-600 tracking-tight">{{ $mrbPendingCount }}</span>
                <span class="text-xs text-slate-500 font-medium">Awaiting Disposition</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>{{ $revisionsCount }} Needs Revision</span>
                <span class="text-rose-600 font-semibold">{{ $rejectedCount }} RTV / Scrap</span>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>QUALITY ACCEPTANCE</span>
                <span class="material-symbols-outlined text-[18px] text-emerald-600">verified</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-emerald-600 tracking-tight">{{ $passRate }}%</span>
                <span class="text-xs text-slate-500 font-medium">Pass Rate</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>Accepted: <b class="text-emerald-700">{{ $acceptedCount }}</b></span>
                <span>Total Inspected: <b class="text-slate-800">{{ $totalLogbooks }}</b></span>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>PLANT INBOUND & WIP</span>
                <span class="material-symbols-outlined text-[18px] text-blue-600">inventory_2</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold text-slate-900 tracking-tight">{{ $totalInbound }}</span>
                <span class="text-xs text-slate-500 font-medium">Total Lots</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>Queue: <b class="text-slate-800">{{ $waitingQueue }}</b></span>
                <span class="text-blue-600 font-medium">{{ $inProgress }} In Inspection</span>
            </div>
        </div>

        <div class="bg-white rounded-xl p-4 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between text-slate-400 text-xs font-semibold">
                <span>SLA AGING MONITOR</span>
                <span class="material-symbols-outlined text-[18px] text-slate-400">schedule</span>
            </div>
            <div class="mt-2 flex items-baseline gap-2">
                <span class="text-2xl font-bold {{ $overdueAgingCount > 0 ? 'text-rose-600' : 'text-slate-900' }} tracking-tight">{{ $overdueAgingCount }}</span>
                <span class="text-xs text-slate-500 font-medium">Lots Overdue (&gt;24h)</span>
            </div>
            <div class="mt-2.5 pt-2.5 border-t border-slate-100 flex items-center justify-between text-[11px] text-slate-500">
                <span>{{ $normalAgingCount }} Normal</span>
                <span>{{ $prioritasAgingCount }} Priority</span>
            </div>
        </div>
    </div>

    <!-- Supervisor Analytics Tabs: Defect Pareto & Material Flow -->
    <div class="space-y-4">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div>
                <h2 class="text-base font-bold text-slate-900 tracking-tight">Quality Analytics & Defect Intelligence</h2>
                <p class="text-xs text-slate-500">80/20 Defect Pareto distribution, 7-day acceptance trend, and plant material flow.</p>
            </div>
            <div class="flex items-center gap-1 p-1 rounded-lg bg-slate-100 border border-slate-200 self-start sm:self-auto">
                <button type="button" id="tabParetoBtn" onclick="switchDashboardTab('pareto')"
                    class="px-3.5 py-1.5 rounded-md text-xs font-semibold bg-white text-slate-900 shadow-xs border border-slate-200/80 transition flex items-center gap-1.5">
                    <span class="material-symbols-outlined text-[15px] text-blue-600">bar_chart</span>
                    <span>Defect Pareto & Trend</span>
                </button>
                <button type="button" id="tabFlowBtn" onclick="switchDashboardTab('flow')"
                    class="px-3.5 py-1.5 rounded-md text-xs font-medium text-slate-600 hover:text-slate-900 transition flex items-center gap-1.5">
                    <span class="material-symbols-outlined text-[15px] text-slate-400">show_chart</span>
                    <span>Material Flow</span>
                </button>
            </div>
        </div>

        <!-- Tab 1 (Default for Supervisor): Defect Pareto & 7-Day Trend -->
        <div id="viewPareto" class="grid grid-cols-1 lg:grid-cols-2 gap-6">
            <div class="bg-white rounded-xl p-5 border border-slate-200 shadow-xs">
                <h3 class="text-sm font-bold text-slate-900">Defect Distribution (80/20 Pareto Chart)</h3>
                <p class="text-[11px] text-slate-400">Prioritize CAPA corrective actions on dominant defect categories.</p>
                <div class="mt-4 relative h-64 w-full">
                    <canvas id="paretoChart"></canvas>
                </div>
            </div>
            <div class="bg-white rounded-xl p-5 border border-slate-200 shadow-xs">
                <div class="flex items-center justify-between gap-4">
                    <div>
                        <h3 class="text-sm font-bold text-slate-900">7-Day Inspection Results Trend</h3>
                        <span class="text-[11px] text-slate-400">Period: {{ $trendDates[0] ?? '' }} – {{ end($trendDates) ?: '' }}</span>
                    </div>
                    <div class="flex items-center gap-3 text-xs text-slate-500">
                        <span class="flex items-center gap-1.5"><span class="w-2 h-2 rounded-full bg-emerald-500"></span> Accepted</span>
                        <span class="flex items-center gap-1.5"><span class="w-2 h-2 rounded-full bg-rose-500"></span> MRB / Reject</span>
                    </div>
                </div>
                <div class="mt-4 relative h-64 w-full">
                    <canvas id="trendChart"></canvas>
                </div>
            </div>
        </div>

        <!-- Tab 2: Material Flow & Status Donut -->
        <div id="viewFlow" class="hidden grid grid-cols-1 lg:grid-cols-3 gap-6">
            <div class="lg:col-span-2 bg-white rounded-xl p-5 border border-slate-200 shadow-xs">
                <h3 class="text-sm font-bold text-slate-900">Material Flow Trend (Inbound vs Cleared vs Backlog)</h3>
                <div class="mt-4 relative h-64 w-full">
                    <canvas id="materialFlowChart"></canvas>
                </div>
            </div>
            <div class="bg-white rounded-xl p-5 border border-slate-200 shadow-xs">
                <h3 class="text-sm font-bold text-slate-900">Lot Disposition Breakdown</h3>
                <div class="mt-4 relative h-48 w-full flex items-center justify-center">
                    <canvas id="statusDonutChart"></canvas>
                </div>
                <div class="mt-4 divide-y divide-slate-100 text-xs">
                    <div class="flex justify-between py-1.5"><span>Accepted / Released</span><b class="font-mono">{{ $statusBreakdown['released'] }}</b></div>
                    <div class="flex justify-between py-1.5"><span>Pending MRB Review</span><b class="font-mono text-amber-600">{{ $statusBreakdown['mrb_hold'] }}</b></div>
                    <div class="flex justify-between py-1.5"><span>Rejected / RTV / Scrap</span><b class="font-mono text-rose-600">{{ $statusBreakdown['rejected'] }}</b></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Commodity Yield & Pending MRB Escalation Queue -->
    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div class="bg-white rounded-xl p-5 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between">
                <h3 class="text-sm font-bold text-slate-900">Commodity Quality Yield</h3>
                <span class="text-[11px] text-slate-400">3 Specializations</span>
            </div>
            <div class="mt-4 space-y-3">
                @foreach($commodityStats as $c)
                <div class="p-3 rounded-lg bg-slate-50 border border-slate-200/80">
                    <div class="flex justify-between items-center text-xs mb-1.5">
                        <span class="font-semibold text-slate-800">{{ $c['label'] }}</span>
                        <span class="font-mono font-bold {{ $c['pass_rate'] >= 90 ? 'text-emerald-600' : ($c['pass_rate'] >= 75 ? 'text-amber-600' : 'text-rose-600') }}">
                            {{ $c['pass_rate'] }}% Pass
                        </span>
                    </div>
                    <div class="grid grid-cols-3 gap-1.5 text-center my-2 text-xs">
                        <div class="bg-white py-1 px-1 rounded border border-slate-200/80">
                            <span class="text-[9px] text-slate-400 block">Inspected</span>
                            <span class="font-bold text-slate-800 font-mono">{{ $c['total'] }}</span>
                        </div>
                        <div class="bg-white py-1 px-1 rounded border border-slate-200/80">
                            <span class="text-[9px] text-emerald-600 block">Accepted</span>
                            <span class="font-bold text-emerald-600 font-mono">{{ $c['accepted'] }}</span>
                        </div>
                        <div class="bg-white py-1 px-1 rounded border border-slate-200/80">
                            <span class="text-[9px] text-amber-600 block">WIP/Queue</span>
                            <span class="font-bold text-amber-600 font-mono">{{ $c['waiting'] }}</span>
                        </div>
                    </div>
                </div>
                @endforeach
            </div>
        </div>

        <div class="lg:col-span-2 bg-white rounded-xl p-5 border border-slate-200 shadow-xs">
            <div class="flex items-center justify-between pb-3 border-b border-slate-100">
                <div>
                    <h3 class="text-sm font-bold text-slate-900">MRB Escalation & Revision Oversight Queue</h3>
                    <p class="text-[11px] text-slate-400">Non-conforming lots awaiting Supervisor MRB disposition or inspector revision.</p>
                </div>
                <a href="{{ route('supervisor.mrb.index') }}" class="text-xs font-semibold text-blue-600 hover:text-blue-800">Open MRB Board &rarr;</a>
            </div>
            <div class="mt-3 overflow-x-auto">
                <table class="w-full text-left text-xs">
                    <thead>
                        <tr class="border-b border-slate-200 text-slate-400 font-semibold uppercase text-[10px]">
                            <th class="pb-2">GRN / Lot</th>
                            <th class="pb-2">Component</th>
                            <th class="pb-2">Inspector</th>
                            <th class="pb-2">Status</th>
                            <th class="pb-2 text-right">Decision</th>
                        </tr>
                    </thead>
                    <tbody class="divide-y divide-slate-100">
                        @forelse($urgentMrbQueue as $lb)
                        <tr class="hover:bg-slate-50 transition">
                            <td class="py-2.5 font-mono font-semibold text-blue-600">
                                {{ $lb->receiving->no_grn_iqa ?? '-' }}
                                <span class="block text-[10px] text-slate-400 font-normal">Lot: {{ $lb->receiving->no_lot ?? '-' }}</span>
                            </td>
                            <td class="py-2.5">
                                <div class="font-semibold text-slate-800">{{ $lb->receiving->part->kode_part ?? '-' }}</div>
                                <div class="text-[10px] text-slate-400">{{ $lb->receiving->part->komoditas_label ?? '-' }}</div>
                            </td>
                            <td class="py-2.5 text-slate-700">{{ $lb->inspector->name ?? '-' }}</td>
                            <td class="py-2.5">
                                <span class="px-2 py-0.5 rounded-full text-[10px] font-bold border {{ $lb->status_badge_class }}">
                                    {{ $lb->status_label }}
                                </span>
                            </td>
                            <td class="py-2.5 text-right">
                                @if($lb->status === 'menunggu_penetapan')
                                    <a href="{{ route('supervisor.mrb.show', $lb->id) }}" class="inline-flex items-center gap-1 px-2.5 py-1 rounded-md bg-amber-600 hover:bg-amber-700 text-white font-semibold text-[11px] transition">
                                        <span>Decide MRB</span>
                                    </a>
                                @else
                                    <a href="{{ route('logbooks.show', $lb->id) }}" class="inline-flex items-center gap-1 px-2.5 py-1 rounded-md bg-slate-100 hover:bg-slate-200 text-slate-700 font-medium text-[11px] transition">
                                        <span>View</span>
                                    </a>
                                @endif
                            </td>
                        </tr>
                        @empty
                        <tr>
                            <td colspan="5" class="py-8 text-center text-slate-400 text-xs">
                                No pending MRB escalations or revisions at this time.
                            </td>
                        </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>
    @endif

</div>

@if($user->isMasterData() || $user->isSupervisor())
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
function switchDashboardTab(tab) {
    const viewFlow = document.getElementById('viewFlow');
    const viewPareto = document.getElementById('viewPareto');
    const tabFlowBtn = document.getElementById('tabFlowBtn');
    const tabParetoBtn = document.getElementById('tabParetoBtn');
    if (!viewFlow || !viewPareto) return;

    if (tab === 'flow') {
        viewFlow.classList.remove('hidden');
        viewPareto.classList.add('hidden');
        tabFlowBtn.className = "px-3.5 py-1.5 rounded-md text-xs font-semibold bg-white text-slate-900 shadow-xs border border-slate-200/80 transition flex items-center gap-1.5";
        tabParetoBtn.className = "px-3.5 py-1.5 rounded-md text-xs font-medium text-slate-600 hover:text-slate-900 transition flex items-center gap-1.5";
    } else {
        viewFlow.classList.add('hidden');
        viewPareto.classList.remove('hidden');
        tabFlowBtn.className = "px-3.5 py-1.5 rounded-md text-xs font-medium text-slate-600 hover:text-slate-900 transition flex items-center gap-1.5";
        tabParetoBtn.className = "px-3.5 py-1.5 rounded-md text-xs font-semibold bg-white text-slate-900 shadow-xs border border-slate-200/80 transition flex items-center gap-1.5";
    }
}

document.addEventListener('DOMContentLoaded', function () {
    const flowCtx = document.getElementById('materialFlowChart');
    if (flowCtx) {
        const flowDates = @json($flowDates);
        const flowInboundLots = @json($flowInboundLots);
        const flowInboundQty = @json($flowInboundQty);
        const flowOutboundLots = @json($flowOutboundLots);
        const flowOutboundQty = @json($flowOutboundQty);
        const flowBacklogLots = @json($flowBacklogLots);

        new Chart(flowCtx.getContext('2d'), {
            type: 'line',
            data: {
                labels: flowDates,
                datasets: [
                    {
                        label: 'Inbound Lots',
                        data: flowInboundLots,
                        borderColor: '#2563eb',
                        backgroundColor: 'rgba(37, 99, 235, 0.12)',
                        fill: true,
                        tension: 0.35,
                        borderWidth: 2.5,
                        pointRadius: 4
                    },
                    {
                        label: 'Cleared Lots',
                        data: flowOutboundLots,
                        borderColor: '#10b981',
                        backgroundColor: 'rgba(16, 185, 129, 0.15)',
                        fill: true,
                        tension: 0.35,
                        borderWidth: 2.5,
                        pointRadius: 4
                    },
                    {
                        label: 'Backlog Queue',
                        data: flowBacklogLots,
                        borderColor: '#f59e0b',
                        borderDash: [5, 5],
                        fill: false,
                        tension: 0.35,
                        borderWidth: 2,
                        pointRadius: 3
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                interaction: { mode: 'index', intersect: false },
                scales: {
                    y: { beginAtZero: true, ticks: { precision: 0 } },
                    x: { grid: { display: false } }
                },
                plugins: { legend: { display: false } }
            }
        });
    }

    const donutCtx = document.getElementById('statusDonutChart');
    if (donutCtx) {
        const breakdown = @json($statusBreakdown);
        new Chart(donutCtx.getContext('2d'), {
            type: 'doughnut',
            data: {
                labels: ['Accepted / Released', 'Under Inspection', 'Waiting in Queue', 'Pending MRB', 'Rejected / RTV / Scrap'],
                datasets: [{
                    data: [
                        breakdown.released ?? 0,
                        breakdown.in_inspection ?? 0,
                        breakdown.waiting ?? 0,
                        breakdown.mrb_hold ?? 0,
                        breakdown.rejected ?? 0
                    ],
                    backgroundColor: ['#10b981', '#3b82f6', '#f59e0b', '#f97316', '#ef4444'],
                    borderWidth: 2,
                    borderColor: '#ffffff'
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '72%',
                plugins: { legend: { display: false } }
            }
        });
    }

    const paretoCtx = document.getElementById('paretoChart');
    if (paretoCtx) {
        new Chart(paretoCtx.getContext('2d'), {
            type: 'bar',
            data: {
                labels: @json($paretoLabels),
                datasets: [
                    {
                        label: 'Cumulative %',
                        data: @json($paretoLineData),
                        type: 'line',
                        borderColor: '#f43f5e',
                        borderWidth: 2,
                        pointRadius: 4,
                        yAxisID: 'y1',
                        order: 1
                    },
                    {
                        label: 'Defect Qty (pcs)',
                        data: @json($paretoBarData),
                        backgroundColor: 'rgba(37, 99, 235, 0.75)',
                        borderRadius: 6,
                        yAxisID: 'y',
                        order: 2
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: { type: 'linear', position: 'left', beginAtZero: true },
                    y1: { type: 'linear', position: 'right', min: 0, max: 100, grid: { drawOnChartArea: false } },
                    x: { grid: { display: false } }
                }
            }
        });
    }

    const trendCtx = document.getElementById('trendChart');
    if (trendCtx) {
        new Chart(trendCtx.getContext('2d'), {
            type: 'line',
            data: {
                labels: @json($trendDates),
                datasets: [
                    {
                        label: 'Accepted',
                        data: @json($trendAccepted),
                        borderColor: '#10b981',
                        backgroundColor: 'rgba(16, 185, 129, 0.1)',
                        fill: true,
                        tension: 0.35
                    },
                    {
                        label: 'MRB / Reject',
                        data: @json($trendRejected),
                        borderColor: '#f43f5e',
                        backgroundColor: 'rgba(244, 63, 94, 0.1)',
                        fill: true,
                        tension: 0.35
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: { beginAtZero: true, ticks: { precision: 0 } },
                    x: { grid: { display: false } }
                },
                plugins: { legend: { display: false } }
            }
        });
    }
});
</script>
@endif
@endsection
