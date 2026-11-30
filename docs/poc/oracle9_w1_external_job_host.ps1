# Specific external-job host H for the W1 experiment (D4 e4f039b3 + appendix B1, design ef1d6d71,
# under HD-R1..HD-R6, NH1..NH5, XJ3 and EJ1..EJ6). NOT a guardian, owner, framework or launcher.
#
# Structure (D4 sections 1, 3, 4 and 9.1): one mandatory param block, the entry, the 13 logic
# functions and ONE final call. The logic never touches the SDK: every effect goes through one of
# the 31 ports, whose bodies are DEFINED in the entry and executed only when the logic calls them
# through Invoke-W1XPort. The native job binding is compiled ONLY inside the BindNative port body;
# nothing native runs when this file is parsed, when functions are defined or when the ports
# hashtable is built. The embedded C# has no static initializer or constructor that calls native
# code; job references are opaque, sealed, non-finalizing JobRef objects closed only by CloseRef.
#
# Not measured here (B1 [F] items, XJ3 13): rights R1-R3 and attenuation, Process.Handle authority,
# real non-inheritance, nesting under OUTER, LAST_CLOSE, stdin preamble/EOF, blocking reads and
# writes, real engine stop delivery to catch/park, and silence of Add-Type/interpreter streams.
# A RETAIN outcome parks forever in the entry retention loop; slices are decisions, not deadlines.
#
# Author: Claude2 (session 51ea0d85), claude-opus-5-5/medium.
# Senff policy: AI-generated code requires human and security review before use or merge.
param(
    [Parameter(Mandatory = $true)][string]$BaseExecutable,
    [Parameter(Mandatory = $true)][string]$BaseSha256,
    [Parameter(Mandatory = $true)][long]$BaseSizeBytes
)

function Invoke-W1XHostEntry {
    param([string]$BaseExecutable, [string]$BaseSha256, [long]$BaseSizeBytes)
    Set-StrictMode -Version Latest
    $ErrorActionPreference = 'Stop'
    $C = New-W1XCustody
    # The 31 port bodies (D4 6, B1.6/B1.7). Each body returns ONE four-key carrier. Ordinary
    # exceptions are NOT caught here: they reach Invoke-W1XPort, which keeps FirstFault and maps
    # them to the port failure status. Only PipelineStoppedException is classified as CONTROL.
    $Ports = @{
        OpenAsset = {
            param($Kind)
            try {
                $pins = @{
                    S_MAIN = @('oracle9_w1_external_job_s_main.py', 10029)
                    ENTRY = @('oracle9_w1_external_job_entry.py', 16809)
                    NS = @('oracle9_w1_external_job_adoption.py', 15836)
                    BACKEND = @('pg16_shell_admission_win32.py', 31948)
                }
                $absent = @{ Status = 'ABSENT'; Ref = $null; Number = $null; Number2 = $null }
                $path = $null
                $size = [long]0
                $cap = [long]65536
                if ($Kind -ceq 'BASE') {
                    if ($BaseSha256 -cnotmatch '^[0-9a-f]{64}$') { return $absent }
                    $path = $BaseExecutable
                    $size = $BaseSizeBytes
                    $cap = [long]16777216
                } elseif ($Kind -is [string] -and $pins.ContainsKey($Kind)) {
                    $path = [System.IO.Path]::Combine($PSScriptRoot, $pins[$Kind][0])
                    $size = [long]$pins[$Kind][1]
                } else {
                    return $absent
                }
                # C0 local path rule (C0:64-76): local absolute canonical path on a Fixed drive.
                if ([string]::IsNullOrEmpty($path) -or $path.Length -gt 1024) { return $absent }
                if ($path -cnotmatch '^[A-Za-z]:\\') { return $absent }
                if ($path.IndexOfAny([char[]]@('"', [char]0, "`r", "`n")) -ge 0) { return $absent }
                if ([System.IO.Path]::GetFullPath($path) -cne $path) { return $absent }
                $drive = [System.IO.DriveInfo]::new([System.IO.Path]::GetPathRoot($path))
                if ($drive.DriveType -ne [System.IO.DriveType]::Fixed) { return $absent }
                $info = [System.IO.FileInfo]::new($path)
                $bad = [System.IO.FileAttributes]::ReparsePoint -bor [System.IO.FileAttributes]::Directory
                if (-not $info.Exists -or ($info.Attributes -band $bad) -ne 0) { return $absent }
                if ($size -lt 1 -or $size -gt $cap -or $info.Length -ne $size) { return $absent }
                # The ONE acquisition: a sharing-READ stream, returned at once for custody (C0:93-98).
                $stream = [System.IO.File]::Open($path, [System.IO.FileMode]::Open,
                    [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read)
                return @{ Status = 'OK'; Ref = $stream; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        VerifyAsset = {
            param($Stream, $Kind)
            try {
                $pins = @{
                    S_MAIN = @(10029, '9ef5a21eec69e4f1ccbccd94569e624a00cf9d2bfe36139e8bd687ea9c45496e')
                    ENTRY = @(16809, 'b4826e0b649e37b485b4ca065e225e1103cbd41e19836c2ac95ca78172a62e18')
                    NS = @(15836, '465ae9067e0f24fe656259e3757f45e8a5788f55ed177db2ab82160d5b6ba5ae')
                    BACKEND = @(31948, '10c9058f0d6071e86c7b4c8b2566c1ae4c9f78aeba9d92c50687ae6481f22726')
                }
                $unknown = @{ Status = 'UNKNOWN'; Ref = $null; Number = $null; Number2 = $null }
                $mismatch = @{ Status = 'MISMATCH'; Ref = $null; Number = $null; Number2 = $null }
                if ($null -eq $Stream -or $Stream -isnot [System.IO.FileStream]) { return $unknown }
                $size = [long]0
                $digest = $null
                if ($Kind -ceq 'BASE') {
                    $size = $BaseSizeBytes
                    $digest = $BaseSha256
                } elseif ($Kind -is [string] -and $pins.ContainsKey($Kind)) {
                    $size = [long]$pins[$Kind][0]
                    $digest = $pins[$Kind][1]
                } else {
                    return $unknown
                }
                # Size and digest of the SAME retained stream (C0:99-106).
                if ($Stream.Length -ne $size) { return $mismatch }
                $sha = [System.Security.Cryptography.SHA256]::Create()
                $hash = $null
                try {
                    $hash = $sha.ComputeHash($Stream)
                } finally {
                    $sha.Dispose()
                }
                $hex = [System.BitConverter]::ToString($hash).Replace('-', '').ToLowerInvariant()
                if ($hex -cne $digest) { return $mismatch }
                return @{ Status = 'MATCH'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        CloseAsset = {
            param($Stream)
            try {
                $null = $Stream.Dispose()
                return @{ Status = 'CLOSED'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        BindNative = {
            try {
                $failed = @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null }
                # B1.1 steps 1-2: refuse BEFORE any compilation or native effect.
                if ([System.IntPtr]::Size -ne 8 -or -not [System.Environment]::Is64BitProcess) { return $failed }
                $own = @(
                    'Maskgw.W1.ExternalJobHostBindingV1.NativeApi',
                    'Maskgw.W1.ExternalJobHostBindingV1.JobRef'
                )
                foreach ($typeName in $own) {
                    if ($null -ne ($typeName -as [type])) { return $failed }
                }
                # B1.2/B1.3: signatures from the primary facts S01-S13, layouts and constants copied
                # from the pinned backend 10c9058f (BK:24-32, 56, 141-227, 429-486).
                $source = @'
using System;
using System.Runtime.InteropServices;

namespace Maskgw.W1.ExternalJobHostBindingV1
{
    // Opaque job reference: holds the native value only. No finalizer, no SafeHandle, no
    // IDisposable: it never closes by collection. Only NativeApi.CloseRef closes it.
    public sealed class JobRef
    {
        private readonly IntPtr value;

        internal JobRef(IntPtr value)
        {
            this.value = value;
        }

        internal IntPtr Value
        {
            get { return this.value; }
        }
    }

    public static class NativeApi
    {
        public const uint JOB_OBJECT_ASSIGN_PROCESS = 0x0001;
        public const uint JOB_OBJECT_QUERY = 0x0004;
        public const uint JOB_OBJECT_TERMINATE = 0x0008;
        public const int JOB_BASIC_ACCOUNTING = 1;
        public const int JOB_BASIC_PROCESS_ID_LIST = 3;
        public const int JOB_EXTENDED_LIMIT = 9;
        public const uint JOB_LIMIT_ACTIVE_PROCESS = 0x00000008;
        public const uint JOB_LIMIT_BREAKAWAY_OK = 0x00000800;
        public const uint JOB_LIMIT_SILENT_BREAKAWAY_OK = 0x00001000;
        public const uint JOB_LIMIT_KILL_ON_JOB_CLOSE = 0x00002000;
        public const uint LIMIT_FLAGS = JOB_LIMIT_ACTIVE_PROCESS | JOB_LIMIT_KILL_ON_JOB_CLOSE;
        public const uint ACTIVE_PROCESS_LIMIT = 2;
        public const uint TERMINATE_EXIT_CODE = 1;
        public const uint HANDLE_FLAG_INHERIT = 0x00000001;
        public const int ERROR_MORE_DATA = 234;

        [StructLayout(LayoutKind.Sequential)]
        public struct BasicLimit
        {
            public long PerProcessUserTimeLimit;
            public long PerJobUserTimeLimit;
            public uint LimitFlags;
            public UIntPtr MinimumWorkingSetSize;
            public UIntPtr MaximumWorkingSetSize;
            public uint ActiveProcessLimit;
            public UIntPtr Affinity;
            public uint PriorityClass;
            public uint SchedulingClass;
        }

        [StructLayout(LayoutKind.Sequential)]
        public struct IoCounters
        {
            public ulong ReadOperationCount;
            public ulong WriteOperationCount;
            public ulong OtherOperationCount;
            public ulong ReadTransferCount;
            public ulong WriteTransferCount;
            public ulong OtherTransferCount;
        }

        [StructLayout(LayoutKind.Sequential)]
        public struct ExtendedLimit
        {
            public BasicLimit BasicLimitInformation;
            public IoCounters IoInfo;
            public UIntPtr ProcessMemoryLimit;
            public UIntPtr JobMemoryLimit;
            public UIntPtr PeakProcessMemoryUsed;
            public UIntPtr PeakJobMemoryUsed;
        }

        [StructLayout(LayoutKind.Sequential)]
        public struct Accounting
        {
            public long TotalUserTime;
            public long TotalKernelTime;
            public long ThisPeriodTotalUserTime;
            public long ThisPeriodTotalKernelTime;
            public uint TotalPageFaultCount;
            public uint TotalProcesses;
            public uint ActiveProcesses;
            public uint TotalTerminatedProcesses;
        }

        // Fixed capacity 2 (BK:193-198): header of two DWORDs, then ULONG_PTR entries.
        [StructLayout(LayoutKind.Sequential)]
        public struct ProcessIdList
        {
            public uint NumberOfAssignedProcesses;
            public uint NumberOfProcessIdsInList;
            public UIntPtr ProcessId0;
            public UIntPtr ProcessId1;
        }

        // BOOL is a 4-byte int (S13); HANDLE and pointers have native width; SetLastError=true
        // only where a documented failure is read through Marshal.GetLastWin32Error (S11/S12).
        [DllImport("kernel32.dll", EntryPoint = "CreateJobObjectW", CharSet = CharSet.Unicode, SetLastError = true)]
        private static extern IntPtr CreateJobObjectW(IntPtr jobAttributes, string name);

        [DllImport("kernel32.dll", EntryPoint = "SetInformationJobObject", SetLastError = true)]
        private static extern int SetExtendedLimit(IntPtr job, int infoClass, ref ExtendedLimit info, uint length);

        [DllImport("kernel32.dll", EntryPoint = "QueryInformationJobObject", SetLastError = true)]
        private static extern int QueryExtendedLimit(IntPtr job, int infoClass, ref ExtendedLimit info, uint length, out uint returnLength);

        [DllImport("kernel32.dll", EntryPoint = "QueryInformationJobObject", SetLastError = true)]
        private static extern int QueryAccounting(IntPtr job, int infoClass, ref Accounting info, uint length, out uint returnLength);

        [DllImport("kernel32.dll", EntryPoint = "QueryInformationJobObject", SetLastError = true)]
        private static extern int QueryProcessIdList(IntPtr job, int infoClass, ref ProcessIdList info, uint length, out uint returnLength);

        [DllImport("kernel32.dll", EntryPoint = "TerminateJobObject", SetLastError = true)]
        private static extern int TerminateJobObject(IntPtr job, uint exitCode);

        [DllImport("kernel32.dll", EntryPoint = "CloseHandle", SetLastError = true)]
        private static extern int CloseHandle(IntPtr handle);

        [DllImport("kernel32.dll", EntryPoint = "DuplicateHandle", SetLastError = true)]
        private static extern int DuplicateHandle(IntPtr sourceProcess, IntPtr sourceHandle, IntPtr targetProcess, out IntPtr targetHandle, uint desiredAccess, int inheritHandle, uint options);

        // No documented failure return to consume (S02): no SetLastError, no error read.
        [DllImport("kernel32.dll", EntryPoint = "GetCurrentProcess")]
        private static extern IntPtr GetCurrentProcess();

        [DllImport("kernel32.dll", EntryPoint = "GetHandleInformation", SetLastError = true)]
        private static extern int GetHandleInformation(IntPtr handle, out uint flags);

        // Valid job output: not null and not all bits set, as an unsigned native-width value
        // (same criterion as BK:22, 308-309). Never applied to the pseudo-handle of S02.
        private static bool ValidJob(IntPtr handle)
        {
            ulong bits = unchecked((ulong)handle.ToInt64());
            return bits != 0UL && bits != ulong.MaxValue;
        }

        private static long Offset(Type type, string field)
        {
            return Marshal.OffsetOf(type, field).ToInt64();
        }

        private static bool PidOk(UIntPtr pid)
        {
            ulong value = pid.ToUInt64();
            return value > 0UL && value < 0x100000000UL;
        }

        // x64 guard (BK:202-227): pure size/offset comparison, no native call.
        public static bool LayoutOk()
        {
            return IntPtr.Size == 8
                && Marshal.SizeOf(typeof(BasicLimit)) == 64
                && Marshal.SizeOf(typeof(ExtendedLimit)) == 144
                && Marshal.SizeOf(typeof(Accounting)) == 48
                && Marshal.SizeOf(typeof(ProcessIdList)) == 24
                && Offset(typeof(BasicLimit), "LimitFlags") == 16
                && Offset(typeof(BasicLimit), "ActiveProcessLimit") == 40
                && Offset(typeof(ExtendedLimit), "IoInfo") == 64
                && Offset(typeof(ExtendedLimit), "ProcessMemoryLimit") == 112
                && Offset(typeof(Accounting), "TotalProcesses") == 36
                && Offset(typeof(Accounting), "ActiveProcesses") == 40
                && Offset(typeof(ProcessIdList), "ProcessId0") == 8;
        }

        // 1 = OK, 0 = FAILED (NULL, S06), 2 = UNKNOWN (non-null invalid output).
        // The ONE producing call; only pure wrapping follows a positive return.
        public static int CreateJob(out JobRef job)
        {
            job = null;
            IntPtr output = CreateJobObjectW(IntPtr.Zero, null);
            if (output == IntPtr.Zero)
            {
                return 0;
            }
            if (!ValidJob(output))
            {
                return 2;
            }
            job = new JobRef(output);
            return 1;
        }

        // 1 = OK, 0 = FAILED.
        public static int ConfigureJob(JobRef job)
        {
            ExtendedLimit limits = new ExtendedLimit();
            limits.BasicLimitInformation.LimitFlags = LIMIT_FLAGS;
            limits.BasicLimitInformation.ActiveProcessLimit = ACTIVE_PROCESS_LIMIT;
            uint size = (uint)Marshal.SizeOf(typeof(ExtendedLimit));
            return SetExtendedLimit(job.Value, JOB_EXTENDED_LIMIT, ref limits, size) != 0 ? 1 : 0;
        }

        // 1 = MATCH, 2 = MISMATCH (configuration or INHERIT flag), 0 = FAILED (BK:429-447, B1.5).
        public static int QueryConfig(JobRef job)
        {
            ExtendedLimit info = new ExtendedLimit();
            uint size = (uint)Marshal.SizeOf(typeof(ExtendedLimit));
            uint length = 0;
            if (QueryExtendedLimit(job.Value, JOB_EXTENDED_LIMIT, ref info, size, out length) == 0 || length != size)
            {
                return 0;
            }
            uint flags = info.BasicLimitInformation.LimitFlags;
            bool exact = flags == LIMIT_FLAGS
                && info.BasicLimitInformation.ActiveProcessLimit == ACTIVE_PROCESS_LIMIT
                && (flags & (JOB_LIMIT_BREAKAWAY_OK | JOB_LIMIT_SILENT_BREAKAWAY_OK)) == 0;
            if (!exact)
            {
                return 2;
            }
            uint handleFlags = 0;
            if (GetHandleInformation(job.Value, out handleFlags) == 0)
            {
                return 0;
            }
            return (handleFlags & HANDLE_FLAG_INHERIT) != 0 ? 2 : 1;
        }

        // 1 = OK (total, active), 0 = FAILED (BK:449-461). Domain 0..2 is judged by the logic.
        public static int QueryCounts(JobRef job, out int total, out int active)
        {
            total = 0;
            active = 0;
            Accounting info = new Accounting();
            uint size = (uint)Marshal.SizeOf(typeof(Accounting));
            uint length = 0;
            if (QueryAccounting(job.Value, JOB_BASIC_ACCOUNTING, ref info, size, out length) == 0 || length != size)
            {
                return 0;
            }
            if (info.TotalProcesses > int.MaxValue || info.ActiveProcesses > int.MaxValue)
            {
                return 0;
            }
            total = (int)info.TotalProcesses;
            active = (int)info.ActiveProcesses;
            return 1;
        }

        // 1 = OK (count), 2 = TOO_MANY (only by ERROR_MORE_DATA), 0 = FAILED (BK:463-486).
        public static int QueryMembers(JobRef job, out int count)
        {
            count = 0;
            ProcessIdList info = new ProcessIdList();
            uint size = (uint)Marshal.SizeOf(typeof(ProcessIdList));
            uint length = 0;
            if (QueryProcessIdList(job.Value, JOB_BASIC_PROCESS_ID_LIST, ref info, size, out length) == 0)
            {
                int error = Marshal.GetLastWin32Error();
                return error == ERROR_MORE_DATA ? 2 : 0;
            }
            uint listed = info.NumberOfProcessIdsInList;
            uint header = (uint)Offset(typeof(ProcessIdList), "ProcessId0");
            uint entry = (uint)UIntPtr.Size;
            if (listed != info.NumberOfAssignedProcesses || listed > ACTIVE_PROCESS_LIMIT)
            {
                return 0;
            }
            if (length < header + listed * entry || length > size)
            {
                return 0;
            }
            if ((listed >= 1 && !PidOk(info.ProcessId0)) || (listed >= 2 && !PidOk(info.ProcessId1)))
            {
                return 0;
            }
            count = (int)listed;
            return 1;
        }

        // Q = QUERY|TERMINATE from F inside H (S01-S03). GetCurrentProcess is a preparation
        // before the ONE producing DuplicateHandle; inherit false, options 0. 1 = OK, 2 = UNKNOWN.
        public static int DeriveQ(JobRef full, out JobRef reduced)
        {
            reduced = null;
            IntPtr self = GetCurrentProcess();
            IntPtr output = IntPtr.Zero;
            int ok = DuplicateHandle(self, full.Value, self, out output, JOB_OBJECT_QUERY | JOB_OBJECT_TERMINATE, 0, 0);
            if (ok == 0 || !ValidJob(output))
            {
                return 2;
            }
            reduced = new JobRef(output);
            return 1;
        }

        // C = ASSIGN_PROCESS|QUERY from F into the target process given by the SAME borrowed
        // Process.Handle. The value lives in S; H never closes it. Bits are preserved unsigned.
        // 1 = OK (value 1..2^64-2), 2 = UNKNOWN.
        public static int DeriveC(JobRef full, IntPtr targetProcess, out ulong value)
        {
            value = 0UL;
            IntPtr self = GetCurrentProcess();
            IntPtr output = IntPtr.Zero;
            int ok = DuplicateHandle(self, full.Value, targetProcess, out output, JOB_OBJECT_ASSIGN_PROCESS | JOB_OBJECT_QUERY, 0, 0);
            if (ok == 0)
            {
                return 2;
            }
            ulong bits = unchecked((ulong)output.ToInt64());
            if (bits == 0UL || bits == ulong.MaxValue)
            {
                return 2;
            }
            value = bits;
            return 1;
        }

        // 1 = RETURNED (not success, S09), 0 = RAISED.
        public static int TerminateJob(JobRef job)
        {
            return TerminateJobObject(job.Value, TERMINATE_EXIT_CODE) != 0 ? 1 : 0;
        }

        // 1 = CLOSED, 0 = RAISED; never retried (S10).
        public static int CloseRef(JobRef job)
        {
            return CloseHandle(job.Value) != 0 ? 1 : 0;
        }
    }
}
'@
                $null = Add-Type -TypeDefinition $source -Language CSharp
                # B1.1 step 4: layout guard before any job API is reachable.
                if (-not [Maskgw.W1.ExternalJobHostBindingV1.NativeApi]::LayoutOk()) { return $failed }
                return @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        CreateJob = {
            try {
                $job = $null
                $rc = [Maskgw.W1.ExternalJobHostBindingV1.NativeApi]::CreateJob([ref]$job)
                if ($rc -eq 1) { return @{ Status = 'OK'; Ref = $job; Number = $null; Number2 = $null } }
                if ($rc -eq 0) { return @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null } }
                return @{ Status = 'UNKNOWN'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        ConfigureJob = {
            param($Job)
            try {
                if ($Job -isnot [Maskgw.W1.ExternalJobHostBindingV1.JobRef]) {
                    return @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null }
                }
                $rc = [Maskgw.W1.ExternalJobHostBindingV1.NativeApi]::ConfigureJob($Job)
                if ($rc -eq 1) { return @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null } }
                return @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        QueryConfig = {
            param($Job)
            try {
                if ($Job -isnot [Maskgw.W1.ExternalJobHostBindingV1.JobRef]) {
                    return @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null }
                }
                $rc = [Maskgw.W1.ExternalJobHostBindingV1.NativeApi]::QueryConfig($Job)
                if ($rc -eq 1) { return @{ Status = 'MATCH'; Ref = $null; Number = $null; Number2 = $null } }
                if ($rc -eq 2) { return @{ Status = 'MISMATCH'; Ref = $null; Number = $null; Number2 = $null } }
                return @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        QueryCounts = {
            param($Job)
            try {
                if ($Job -isnot [Maskgw.W1.ExternalJobHostBindingV1.JobRef]) {
                    return @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null }
                }
                $total = 0
                $active = 0
                $rc = [Maskgw.W1.ExternalJobHostBindingV1.NativeApi]::QueryCounts($Job, [ref]$total, [ref]$active)
                if ($rc -eq 1) { return @{ Status = 'OK'; Ref = $null; Number = $total; Number2 = $active } }
                return @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        QueryMembers = {
            param($Job)
            try {
                if ($Job -isnot [Maskgw.W1.ExternalJobHostBindingV1.JobRef]) {
                    return @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null }
                }
                $count = 0
                $rc = [Maskgw.W1.ExternalJobHostBindingV1.NativeApi]::QueryMembers($Job, [ref]$count)
                if ($rc -eq 1) { return @{ Status = 'OK'; Ref = $null; Number = $count; Number2 = $null } }
                if ($rc -eq 2) { return @{ Status = 'TOO_MANY'; Ref = $null; Number = $null; Number2 = $null } }
                return @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        DeriveQ = {
            param($Job)
            try {
                # REFUSED only for a pure input-domain rejection before any SDK call (U3).
                if ($Job -isnot [Maskgw.W1.ExternalJobHostBindingV1.JobRef]) {
                    return @{ Status = 'REFUSED'; Ref = $null; Number = $null; Number2 = $null }
                }
                $reduced = $null
                $rc = [Maskgw.W1.ExternalJobHostBindingV1.NativeApi]::DeriveQ($Job, [ref]$reduced)
                if ($rc -eq 1) { return @{ Status = 'OK'; Ref = $reduced; Number = $null; Number2 = $null } }
                return @{ Status = 'UNKNOWN'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        DeriveC = {
            param($Job, $Proc)
            try {
                # REFUSED only for a pure input-domain rejection before any SDK call (U3).
                if ($Job -isnot [Maskgw.W1.ExternalJobHostBindingV1.JobRef] -or $Proc -isnot [System.Diagnostics.Process]) {
                    return @{ Status = 'REFUSED'; Ref = $null; Number = $null; Number2 = $null }
                }
                # Borrowed from the SAME retained instance; an ordinary exception here propagates
                # (UNKNOWN with FirstFault). Never closed by H, never a PID reopen.
                $target = $Proc.Handle
                $value = [UInt64]0
                $rc = [Maskgw.W1.ExternalJobHostBindingV1.NativeApi]::DeriveC($Job, $target, [ref]$value)
                if ($rc -eq 1) { return @{ Status = 'OK'; Ref = $null; Number = $value; Number2 = $null } }
                return @{ Status = 'UNKNOWN'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        TerminateJob = {
            param($Job)
            try {
                if ($Job -isnot [Maskgw.W1.ExternalJobHostBindingV1.JobRef]) {
                    return @{ Status = 'RAISED'; Ref = $null; Number = $null; Number2 = $null }
                }
                $rc = [Maskgw.W1.ExternalJobHostBindingV1.NativeApi]::TerminateJob($Job)
                if ($rc -eq 1) { return @{ Status = 'RETURNED'; Ref = $null; Number = $null; Number2 = $null } }
                return @{ Status = 'RAISED'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        CloseRef = {
            param($Job)
            try {
                if ($Job -isnot [Maskgw.W1.ExternalJobHostBindingV1.JobRef]) {
                    return @{ Status = 'RAISED'; Ref = $null; Number = $null; Number2 = $null }
                }
                $rc = [Maskgw.W1.ExternalJobHostBindingV1.NativeApi]::CloseRef($Job)
                if ($rc -eq 1) { return @{ Status = 'CLOSED'; Ref = $null; Number = $null; Number2 = $null } }
                return @{ Status = 'RAISED'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        NewProcess = {
            try {
                # Instance allocated and returned at once for custody, before any StartInfo (C0:170-171).
                $proc = [System.Diagnostics.Process]::new()
                return @{ Status = 'OK'; Ref = $proc; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        ConfigureProcess = {
            param($Proc, $Arguments)
            try {
                if ($Proc -isnot [System.Diagnostics.Process] -or $Arguments -isnot [string]) {
                    return @{ Status = 'FAILED'; Ref = $null; Number = $null; Number2 = $null }
                }
                # C0:153-169 with stdin also redirected (NEW, S14); no shell, no window, clean environment.
                $psi = [System.Diagnostics.ProcessStartInfo]::new()
                $psi.FileName = $BaseExecutable
                $psi.Arguments = $Arguments
                $psi.WorkingDirectory = $PSScriptRoot
                $psi.UseShellExecute = $false
                $psi.CreateNoWindow = $true
                $psi.WindowStyle = [System.Diagnostics.ProcessWindowStyle]::Hidden
                $psi.RedirectStandardOutput = $true
                $psi.RedirectStandardError = $true
                $psi.RedirectStandardInput = $true
                $null = $psi.EnvironmentVariables.Clear()
                $Proc.StartInfo = $psi
                return @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        StartS = {
            param($Proc)
            try {
                $started = $Proc.Start()
                if ($started -eq $true) { return @{ Status = 'TRUE'; Ref = $null; Number = $null; Number2 = $null } }
                return @{ Status = 'FALSE'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        Associated = {
            param($Proc)
            try {
                # Association of the SAME instance (C0:179); the identifier is never kept or reused.
                $null = $Proc.Id
                return @{ Status = 'TRUE'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        CaptureIn = {
            param($Proc)
            try {
                # Byte stream under the text writer (S14/S15); the writer API is never used.
                $stream = $Proc.StandardInput.BaseStream
                return @{ Status = 'OK'; Ref = $stream; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        CaptureOut = {
            param($Proc)
            try {
                $stream = $Proc.StandardOutput.BaseStream
                return @{ Status = 'OK'; Ref = $stream; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        CaptureErr = {
            param($Proc)
            try {
                $stream = $Proc.StandardError.BaseStream
                return @{ Status = 'OK'; Ref = $stream; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        KillS = {
            param($Proc)
            try {
                $null = $Proc.Kill()
                return @{ Status = 'RETURNED'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        DisposeS = {
            param($Proc)
            try {
                # Disposes the SAME instance; its internal process handle is the instance's own.
                $null = $Proc.Dispose()
                return @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        WriteIn = {
            param($Stream, $Buffer, $Count)
            try {
                if ($Buffer -isnot [byte[]] -or $Count -isnot [int] -or $Count -lt 1 -or $Count -gt $Buffer.Length) {
                    return @{ Status = 'RAISED'; Ref = $null; Number = $null; Number2 = $null }
                }
                $null = $Stream.Write($Buffer, 0, $Count)
                return @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        FlushIn = {
            param($Stream)
            try {
                $null = $Stream.Flush()
                return @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        CloseIn = {
            param($Stream)
            try {
                $null = $Stream.Close()
                return @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        ReadOut = {
            param($Stream, $Buffer, $Offset, $Count)
            try {
                if ($Buffer -isnot [byte[]] -or $Offset -isnot [int] -or $Count -isnot [int] -or
                    $Offset -lt 0 -or $Count -lt 1 -or $Offset + $Count -gt $Buffer.Length) {
                    return @{ Status = 'INVALID'; Ref = $null; Number = $null; Number2 = $null }
                }
                $got = $Stream.Read($Buffer, $Offset, $Count)
                if ($got -isnot [int] -or $got -lt 0 -or $got -gt $Count) {
                    return @{ Status = 'INVALID'; Ref = $null; Number = $null; Number2 = $null }
                }
                return @{ Status = 'OK'; Ref = $null; Number = $got; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        ReadErr = {
            param($Stream, $Buffer, $Offset, $Count)
            try {
                if ($Buffer -isnot [byte[]] -or $Offset -isnot [int] -or $Count -isnot [int] -or
                    $Offset -lt 0 -or $Count -lt 1 -or $Offset + $Count -gt $Buffer.Length) {
                    return @{ Status = 'INVALID'; Ref = $null; Number = $null; Number2 = $null }
                }
                $got = $Stream.Read($Buffer, $Offset, $Count)
                if ($got -isnot [int] -or $got -lt 0 -or $got -gt $Count) {
                    return @{ Status = 'INVALID'; Ref = $null; Number = $null; Number2 = $null }
                }
                return @{ Status = 'OK'; Ref = $null; Number = $got; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        EmitRecord = {
            param($Line)
            try {
                # The ONLY stdout writer of H: the line plus exactly one LF, then flush (C0:280-282).
                if ($Line -isnot [string]) {
                    return @{ Status = 'RAISED'; Ref = $null; Number = $null; Number2 = $null }
                }
                $null = [Console]::Out.Write($Line + "`n")
                $null = [Console]::Out.Flush()
                return @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        Sleep = {
            param($Slice)
            try {
                $null = Start-Sleep -Milliseconds $Slice
                return @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        WaitExit = {
            param($Proc, $Slice)
            try {
                # Positive exit only as wait true AND HasExited of the SAME instance (C0:189-190).
                $done = $Proc.WaitForExit([int]$Slice)
                if ($done -and $Proc.HasExited) { return @{ Status = 'EXITED'; Ref = $null; Number = $null; Number2 = $null } }
                return @{ Status = 'RUNNING'; Ref = $null; Number = $null; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
        ExitCode = {
            param($Proc)
            try {
                $code = $Proc.ExitCode
                return @{ Status = 'OK'; Ref = $null; Number = $code; Number2 = $null }
            } catch [System.Management.Automation.PipelineStoppedException] {
                return @{ Status = 'CONTROL'; Ref = $_.Exception; Number = $null; Number2 = $null }
            }
        }
    }
    $o = 'RETAIN'
    try {
        $o = Invoke-W1XHostLogic $Ports $C $BaseExecutable $PSScriptRoot
    } catch {
        if ($null -eq $C.FirstFault) { $C.FirstFault = $_.Exception }
        if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
        $o = 'RETAIN'
    }
    if ($o -ceq 'EMITTED') { exit 0 }
    if ($o -ceq 'EMIT_RAISED') { exit 3 }
    while ($true) {
        try { $null = & $Ports['Sleep'] 1000 } catch { }
    }
}

function New-W1XCustody {
    $c = @{
        Asset = @{ BASE = $null; S_MAIN = $null; ENTRY = $null; NS = $null; BACKEND = $null }
        AssetState = @{ BASE = 'NONE'; S_MAIN = 'NONE'; ENTRY = 'NONE'; NS = 'NONE'; BACKEND = 'NONE' }
        Bind = 'NONE'
        F = $null
        Q = $null
        FState = 'NONE'
        QState = 'NONE'
        Pre = 'NOT_RUN'
        PS = $null
        PSState = 'NONE'
        Start = 'NEVER_ATTEMPTED'
        In = $null
        Out = $null
        Err = $null
        Streams = 'NONE'
        InState = 'NONE'
        CValue = $null
        CState = 'NOT_ATTEMPTED'
        Xfer = 'NOT_ATTEMPTED'
        Ack = 'NONE'
        AckExtra = 0
        Unconfirmed = $false
        Exited = $false
        ExitCode = $null
        Fallback = $false
        Run = 'NOT_RUN'
        PostTotal = $null
        PostActive = $null
        PostMembers = $null
        XTerm = 'NOT_REQUESTED'
        XClose = $null
        OutExtra = $false
        StderrPresent = $false
        FirstError = 'NONE'
        FirstFault = $null
        FirstControl = $null
    }
    return $c
}

function Invoke-W1XPort {
    param([hashtable]$Ports, [hashtable]$C, [string]$Name, [object[]]$Arguments)
    # Closed status domain per port (D4 6), including its own failure status.
    $domain = @{
        OpenAsset = @('OK', 'ABSENT', 'UNKNOWN'); VerifyAsset = @('MATCH', 'MISMATCH', 'UNKNOWN')
        CloseAsset = @('CLOSED', 'RAISED'); BindNative = @('OK', 'FAILED', 'UNKNOWN')
        CreateJob = @('OK', 'FAILED', 'UNKNOWN'); ConfigureJob = @('OK', 'FAILED', 'UNKNOWN')
        DeriveQ = @('OK', 'REFUSED', 'UNKNOWN'); DeriveC = @('OK', 'REFUSED', 'UNKNOWN')
        TerminateJob = @('RETURNED', 'RAISED'); CloseRef = @('CLOSED', 'RAISED')
        NewProcess = @('OK', 'UNKNOWN'); ConfigureProcess = @('OK', 'FAILED', 'UNKNOWN')
        StartS = @('TRUE', 'FALSE', 'RAISED'); Associated = @('TRUE', 'FALSE', 'RAISED')
        CaptureIn = @('OK', 'UNKNOWN'); CaptureOut = @('OK', 'UNKNOWN'); CaptureErr = @('OK', 'UNKNOWN')
        KillS = @('RETURNED', 'RAISED'); DisposeS = @('OK', 'RAISED')
        WriteIn = @('OK', 'RAISED'); FlushIn = @('OK', 'RAISED'); CloseIn = @('OK', 'RAISED')
        EmitRecord = @('OK', 'RAISED'); Sleep = @('OK', 'RAISED')
        QueryConfig = @('MATCH', 'MISMATCH', 'FAILED', 'UNKNOWN'); QueryCounts = @('OK', 'FAILED', 'UNKNOWN')
        QueryMembers = @('OK', 'TOO_MANY', 'FAILED', 'UNKNOWN'); WaitExit = @('EXITED', 'RUNNING', 'RAISED')
        ExitCode = @('OK', 'UNKNOWN'); ReadOut = @('OK', 'RAISED', 'INVALID'); ReadErr = @('OK', 'RAISED', 'INVALID')
    }
    # Failure status for an ordinary exception or an invalid form ("Falha" column of D4 6).
    $failure = @{
        OpenAsset = 'UNKNOWN'; VerifyAsset = 'UNKNOWN'; CloseAsset = 'RAISED'; BindNative = 'UNKNOWN'
        CreateJob = 'UNKNOWN'; ConfigureJob = 'UNKNOWN'; DeriveQ = 'UNKNOWN'; DeriveC = 'UNKNOWN'
        TerminateJob = 'RAISED'; CloseRef = 'RAISED'; NewProcess = 'UNKNOWN'; ConfigureProcess = 'UNKNOWN'
        StartS = 'RAISED'; Associated = 'RAISED'; CaptureIn = 'UNKNOWN'; CaptureOut = 'UNKNOWN'
        CaptureErr = 'UNKNOWN'; KillS = 'RAISED'; DisposeS = 'RAISED'; WriteIn = 'RAISED'
        FlushIn = 'RAISED'; CloseIn = 'RAISED'; EmitRecord = 'RAISED'; Sleep = 'RAISED'
        QueryConfig = 'UNKNOWN'; QueryCounts = 'UNKNOWN'; QueryMembers = 'UNKNOWN'; WaitExit = 'RAISED'
        ExitCode = 'UNKNOWN'; ReadOut = 'RAISED'; ReadErr = 'RAISED'
    }
    $acquire = @('OpenAsset', 'CreateJob', 'DeriveQ', 'NewProcess', 'CaptureIn', 'CaptureOut', 'CaptureErr')
    $raw = $null
    $fault = $false
    try {
        $raw = & $Ports[$Name] @Arguments
    } catch {
        $fault = $true
        if ($null -eq $C.FirstFault) {
            $C.FirstFault = $_.Exception
        }
    }
    $out = @{ Status = $failure[$Name]; Ref = $null; Number = $null; Number2 = $null }
    $form = 'INVALID'
    $s = $null
    $n1 = $null
    $n2 = $null
    if ($fault) {
        $form = 'FAULT'
    } elseif ($null -ne $raw -and $raw.GetType() -eq [hashtable] -and $raw.Count -eq 4 -and
        $raw.ContainsKey('Status') -and $raw.ContainsKey('Ref') -and $raw.ContainsKey('Number') -and
        $raw.ContainsKey('Number2')) {
        $s = $raw.Status
        $n1 = $raw.Number
        $n2 = $raw.Number2
        $hasRef = $null -ne $raw.Ref
        if ($null -ne $s -and $s.GetType() -eq [string]) {
            if ($s -ceq 'CONTROL') {
                if ($hasRef -and $null -eq $n1 -and $null -eq $n2) {
                    $form = 'CONTROL'
                }
            } elseif ($domain[$Name] -ccontains $s) {
                $want1 = 'NONE'
                $want2 = 'NONE'
                if ($s -ceq 'OK' -and $Name -ceq 'QueryCounts') {
                    $want1 = 'INT'
                    $want2 = 'INT'
                }
                if ($s -ceq 'OK' -and @('QueryMembers', 'ExitCode', 'ReadOut', 'ReadErr') -ccontains $Name) {
                    $want1 = 'INT'
                }
                if ($s -ceq 'OK' -and $Name -ceq 'DeriveC') {
                    $want1 = 'UINT64'
                }
                $ok1 = $null -eq $n1
                if ($want1 -ceq 'INT') {
                    $ok1 = $null -ne $n1 -and $n1.GetType() -eq [int]
                }
                if ($want1 -ceq 'UINT64') {
                    $ok1 = $null -ne $n1 -and $n1.GetType() -eq [UInt64]
                }
                $ok2 = $null -eq $n2
                if ($want2 -ceq 'INT') {
                    $ok2 = $null -ne $n2 -and $n2.GetType() -eq [int]
                }
                $refWanted = $s -ceq 'OK' -and $acquire -ccontains $Name
                if ($ok1 -and $ok2 -and $hasRef -eq $refWanted) {
                    $form = 'VALID'
                }
            }
        }
    }
    if ($form -ceq 'CONTROL') {
        $out.Status = 'CONTROL'
        $out.Ref = $raw.Ref
        if ($null -eq $C.FirstControl) {
            $C.FirstControl = $raw.Ref
        }
        if ($C.FirstError -ceq 'NONE') {
            $C.FirstError = 'CONTROL'
        }
    } elseif ($form -ceq 'VALID') {
        $out.Status = $s
        $out.Ref = $raw.Ref
        $out.Number = $n1
        $out.Number2 = $n2
    } elseif ($form -ceq 'INVALID') {
        # Invalid form fixes INTERNAL before the later category of the step (HT-R1).
        if ($C.FirstError -ceq 'NONE') {
            $C.FirstError = 'INTERNAL'
        }
    }
    return $out
}

function Invoke-W1XHostLogic {
    param([hashtable]$Ports, [hashtable]$C, [string]$Application, [string]$Directory)
    $kinds = @('BASE', 'S_MAIN', 'ENTRY', 'NS', 'BACKEND')
    $refuse = $false

    # 1. Preflight (D4 7.1): open and retain each asset, then verify the SAME stream.
    foreach ($k in $kinds) {
        $r = Invoke-W1XPort $Ports $C 'OpenAsset' @($k)
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if ($r.Status -ceq 'ABSENT') {
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'ASSET' }
            $refuse = $true
            break
        }
        if ($r.Status -cne 'OK') {
            $C.AssetState[$k] = 'UNKNOWN'
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
            return 'RETAIN'
        }
        $C.Asset[$k] = $r.Ref
        $C.AssetState[$k] = 'OPEN'
        $v = Invoke-W1XPort $Ports $C 'VerifyAsset' @($C.Asset[$k], $k)
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if ($v.Status -ceq 'MATCH') {
            $C.AssetState[$k] = 'VERIFIED'
        } elseif ($v.Status -ceq 'MISMATCH') {
            $C.AssetState[$k] = 'MISMATCH'
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'ASSET' }
            $refuse = $true
            break
        } else {
            $C.AssetState[$k] = 'UNKNOWN'
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
            return 'RETAIN'
        }
    }
    if (-not $refuse) {
        $appOk = Test-W1XLocalPath $Application
        $dirOk = Test-W1XLocalPath $Directory
        if (-not ($appOk -and $dirOk)) {
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'PARAM' }
            $refuse = $true
        }
    }

    # 2. Binding, without job effect (D4 7.2).
    if (-not $refuse) {
        $b = Invoke-W1XPort $Ports $C 'BindNative' @()
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if ($b.Status -ceq 'OK') {
            $C.Bind = 'OK'
        } else {
            $C.Bind = 'UNKNOWN'
            if ($b.Status -ceq 'FAILED') { $C.Bind = 'FAILED' }
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
            $refuse = $true
        }
    }

    # 3. Creation of J (D4 7.3). An uncertain creation is a declared residue, never closed.
    if (-not $refuse) {
        $j = Invoke-W1XPort $Ports $C 'CreateJob' @()
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if ($j.Status -ceq 'OK') {
            $C.F = $j.Ref
            $C.FState = 'KNOWN'
        } else {
            $C.FState = 'UNKNOWN'
            if ($j.Status -ceq 'FAILED') { $C.FState = 'REFUSED' }
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XJOB_CREATE' }
            $refuse = $true
        }
    }

    $released = 'RETAIN'
    if ($refuse) {
        # NO_JOB release: close only the assets positively opened.
        foreach ($k in $kinds) {
            if (@('OPEN', 'VERIFIED', 'MISMATCH') -ccontains $C.AssetState[$k]) {
                $x = Invoke-W1XPort $Ports $C 'CloseAsset' @($C.Asset[$k])
                if ($null -ne $C.FirstControl) { return 'RETAIN' }
                if ($x.Status -ceq 'CLOSED') {
                    $C.AssetState[$k] = 'CLOSED'
                } else {
                    $C.AssetState[$k] = 'CLOSE_RAISED'
                    if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'ASSET_CLOSE_RAISED' }
                    return 'RETAIN'
                }
            }
        }
        $C.XClose = 'NO_JOB'
        $released = 'RELEASED'
    } else {
        # 4. Configuration and pre tuple by F (D4 7.4).
        $cfg = Invoke-W1XPort $Ports $C 'ConfigureJob' @($C.F)
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if ($cfg.Status -ceq 'OK') {
            $pre = Read-W1XTuple $Ports $C 'F'
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            $qc = Invoke-W1XPort $Ports $C 'QueryConfig' @($C.F)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            $preState = 'OK'
            if (-not $pre.Valid) {
                $preState = 'UNKNOWN'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XJOB_PRE' }
            } elseif ($pre.Total -ne 0 -or $pre.Active -ne 0 -or $pre.Members -ne 0) {
                $preState = 'MISMATCH'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XJOB_PRE' }
            }
            if ($qc.Status -ceq 'MISMATCH') {
                if ($preState -ceq 'OK') { $preState = 'MISMATCH' }
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XJOB_CONFIG' }
            } elseif ($qc.Status -cne 'MATCH') {
                $preState = 'UNKNOWN'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XJOB_CONFIG' }
            }
            $C.Pre = $preState
        } else {
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XJOB_CONFIG' }
        }

        # 5. Attenuated Q from F (D4 7.5). An uncertain Q is never used nor closed.
        $dq = Invoke-W1XPort $Ports $C 'DeriveQ' @($C.F)
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if ($dq.Status -ceq 'OK') {
            $C.Q = $dq.Ref
            $C.QState = 'KNOWN'
        } else {
            $C.QState = 'UNKNOWN'
            if ($dq.Status -ceq 'REFUSED') { $C.QState = 'REFUSED' }
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XJOB_ATTENUATE' }
        }

        # 6. Process allocation and configuration (D4 7.6).
        $startable = $C.Pre -ceq 'OK' -and $C.QState -ceq 'KNOWN'
        if ($startable) {
            $np = Invoke-W1XPort $Ports $C 'NewProcess' @()
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if ($np.Status -cne 'OK') {
                $C.PSState = 'UNKNOWN'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'S_START' }
                return 'RETAIN'
            }
            $C.PS = $np.Ref
            $C.PSState = 'ALLOCATED'
            $sMain = $Directory + '\' + 'oracle9_w1_external_job_s_main.py'
            $lastChar = $Directory[$Directory.Length - 1]
            if ($lastChar -ceq '\' -or $lastChar -ceq '/') {
                $sMain = $Directory + 'oracle9_w1_external_job_s_main.py'
            }
            $sArguments = Format-W1XArguments $sMain $Application $Directory
            $cp = Invoke-W1XPort $Ports $C 'ConfigureProcess' @($C.PS, $sArguments)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if ($cp.Status -ceq 'OK') {
                $C.PSState = 'CONFIGURED'
            } elseif ($cp.Status -ceq 'FAILED') {
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'S_START' }
                $startable = $false
            } else {
                $C.PSState = 'UNKNOWN'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'S_START' }
                return 'RETAIN'
            }
        }

        if (-not $startable) {
            # 6.A Branch without Start.
            $released = Invoke-W1XPreStartRelease $Ports $C
        } else {
            # 7. One Start; UNCERTAIN is recorded BEFORE it (C0:176-178).
            $C.Start = 'UNCERTAIN'
            $st = Invoke-W1XPort $Ports $C 'StartS' @($C.PS)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            $as = Invoke-W1XPort $Ports $C 'Associated' @($C.PS)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if (-not ($st.Status -ceq 'TRUE' -and $as.Status -ceq 'TRUE')) {
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'S_START' }
                return 'RETAIN'
            }
            $C.Start = 'POSITIVE'

            # 8. Streams; the first UNKNOWN retains directly.
            $ci = Invoke-W1XPort $Ports $C 'CaptureIn' @($C.PS)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if ($ci.Status -cne 'OK') {
                $C.Streams = 'UNKNOWN'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
                return 'RETAIN'
            }
            $C.In = $ci.Ref
            $co = Invoke-W1XPort $Ports $C 'CaptureOut' @($C.PS)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if ($co.Status -cne 'OK') {
                $C.Streams = 'UNKNOWN'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
                return 'RETAIN'
            }
            $C.Out = $co.Ref
            $ce = Invoke-W1XPort $Ports $C 'CaptureErr' @($C.PS)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if ($ce.Status -cne 'OK') {
                $C.Streams = 'UNKNOWN'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
                return 'RETAIN'
            }
            $C.Err = $ce.Ref
            $C.Streams = 'OK'
            $C.InState = 'OPEN'

            # 9. C for S, then the single W1XT1 write (D4 8.1).
            $dc = Invoke-W1XPort $Ports $C 'DeriveC' @($C.F, $C.PS)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            $cStatus = $dc.Status
            $hex = ''
            if ($cStatus -ceq 'OK') {
                $C.CValue = $dc.Number
                # Domain 1..2^64-2 of the exact UInt64: zero numerically, the all-ones value by its
                # exact hex text (no double/signed comparison can represent the upper bound).
                if ($C.CValue -eq 0) {
                    $cStatus = 'UNKNOWN'
                } else {
                    $hex = $C.CValue.ToString('x')
                    if ($hex -ceq 'ffffffffffffffff') { $cStatus = 'UNKNOWN' }
                }
                if ($cStatus -cne 'OK') {
                    $C.CValue = $null
                    $hex = ''
                    if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
                }
            }
            $wStep = 'NONE'
            if ($cStatus -ceq 'OK') {
                $C.CState = 'OK'
                $buf = [byte[]]::new(23)
                $bytes = [System.Text.Encoding]::ASCII.GetBytes('W1XT1 ' + $hex)
                $i = 0
                while ($i -lt $bytes.Length) {
                    $buf[$i] = $bytes[$i]
                    $i = $i + 1
                }
                $buf[$i] = 10
                $count = $i + 1
                $wStep = 'OK'
                $wr = Invoke-W1XPort $Ports $C 'WriteIn' @($C.In, $buf, $count)
                if ($null -ne $C.FirstControl) { return 'RETAIN' }
                if ($wr.Status -cne 'OK') { $wStep = 'RAISED' }
                if ($wStep -ceq 'OK') {
                    $fl = Invoke-W1XPort $Ports $C 'FlushIn' @($C.In)
                    if ($null -ne $C.FirstControl) { return 'RETAIN' }
                    if ($fl.Status -cne 'OK') { $wStep = 'RAISED' }
                }
            } elseif ($cStatus -ceq 'REFUSED') {
                $C.CState = 'REFUSED'
                $C.Xfer = 'REFUSED_NO_EFFECT'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'DUP_REFUSED' }
            } else {
                $C.CState = 'UNKNOWN'
                $C.Xfer = 'UNKNOWN'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XFER_UNKNOWN' }
            }
            # Exactly ONE CloseIn after positive streams, whatever happened before; no retry.
            $cl = Invoke-W1XPort $Ports $C 'CloseIn' @($C.In)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if ($cl.Status -ceq 'OK') {
                $C.InState = 'CLOSED'
            } else {
                $C.InState = 'CLOSE_RAISED'
                if ($wStep -ceq 'OK') { $wStep = 'RAISED' }
            }
            if ($wStep -ceq 'OK') {
                $C.Xfer = 'WRITTEN'
            } elseif ($wStep -ceq 'RAISED') {
                $C.Xfer = 'UNKNOWN'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XFER_UNKNOWN' }
            }

            # 10. F closes once the attempt of C ended, with Q KNOWN (7.A on RAISED).
            $cf = Invoke-W1XPort $Ports $C 'CloseRef' @($C.F)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if ($cf.Status -ceq 'CLOSED') {
                $C.FState = 'CLOSED'
            } else {
                $C.FState = 'CLOSE_RAISED'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'F_CLOSE_RAISED' }
                return 'RETAIN'
            }

            # 11. Live ack, only after WRITTEN (D4 8.2).
            if ($C.Xfer -ceq 'WRITTEN') {
                $ack = Read-W1XAck $Ports $C
                if ($null -ne $C.FirstControl) { return 'RETAIN' }
                if ($ack.Ack -ceq 'ADOPTED') {
                    $C.Ack = 'ADOPTED'
                    $C.Xfer = 'ACKED'
                    $C.AckExtra = $ack.Extra
                } elseif ($ack.Ack -ceq 'REFUSED') {
                    $C.Ack = 'REFUSED'
                    $C.Xfer = 'ACKED'
                    $C.AckExtra = $ack.Extra
                    if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'ACK_REFUSED' }
                } elseif ($ack.Ack -ceq 'MISSING') {
                    $C.Ack = 'MISSING'
                    if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'ACK_MISSING' }
                } else {
                    $C.Ack = 'MALFORMED'
                    if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'ACK_MALFORMED' }
                }
            }

            # 12. One informative tuple by Q.
            $run = Read-W1XTuple $Ports $C 'Q'
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if (-not $run.Valid) {
                $C.Run = 'UNKNOWN'
            } elseif ($run.Active -gt 0) {
                $C.Run = 'ACTIVE'
            } elseif ($run.Total -gt 0) {
                $C.Run = 'ENDED'
            } else {
                $C.Run = 'EMPTY'
            }

            # 13. Decision budget of C0 (30 x 500), at most one fallback kill, 30 more slices.
            for ($i = 0; $i -lt 30; $i = $i + 1) {
                $we = Invoke-W1XPort $Ports $C 'WaitExit' @($C.PS, 500)
                if ($null -ne $C.FirstControl) { return 'RETAIN' }
                if ($we.Status -ceq 'EXITED') {
                    $C.Exited = $true
                    break
                }
            }
            if (-not $C.Exited) {
                $ks = Invoke-W1XPort $Ports $C 'KillS' @($C.PS)
                if ($null -ne $C.FirstControl) { return 'RETAIN' }
                $C.Fallback = $true
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'S_EXIT_FALLBACK' }
                for ($i = 0; $i -lt 30; $i = $i + 1) {
                    $we = Invoke-W1XPort $Ports $C 'WaitExit' @($C.PS, 500)
                    if ($null -ne $C.FirstControl) { return 'RETAIN' }
                    if ($we.Status -ceq 'EXITED') {
                        $C.Exited = $true
                        break
                    }
                }
            }
            if (-not $C.Exited) {
                return 'RETAIN'
            }

            # 14. After the positive exit.
            $released = Invoke-W1XPostExit $Ports $C
        }
    }
    if ($released -cne 'RELEASED') {
        return 'RETAIN'
    }

    # Emission (D4 8.4): coherent record, one line, ONE attempt.
    $rec = New-W1XRecord $C
    $coherent = Test-W1XRecordCoherence $rec
    if (-not $coherent) {
        return 'RETAIN'
    }
    $line = ConvertTo-W1XRecordLine $rec
    if ($null -eq $line -or $line.GetType() -ne [string]) {
        return 'RETAIN'
    }
    if ($line.Length -lt 1 -or $line.Length -gt 511) {
        return 'RETAIN'
    }
    $em = Invoke-W1XPort $Ports $C 'EmitRecord' @($line)
    if ($null -ne $C.FirstControl) { return 'RETAIN' }
    if ($em.Status -ceq 'OK') {
        return 'EMITTED'
    }
    return 'EMIT_RAISED'
}

function Invoke-W1XPreStartRelease {
    param([hashtable]$Ports, [hashtable]$C)
    # 6.A.1 Fresh complete reread by F; only a valid (0,0,0) continues.
    $t = Read-W1XTuple $Ports $C 'F'
    if ($null -ne $C.FirstControl) { return 'RETAIN' }
    $zero = $t.Valid -and $t.Total -eq 0 -and $t.Active -eq 0 -and $t.Members -eq 0
    if (-not $zero) {
        return 'RETAIN'
    }
    # 6.A.2 F closes while Q (if any) is still KNOWN.
    $cf = Invoke-W1XPort $Ports $C 'CloseRef' @($C.F)
    if ($null -ne $C.FirstControl) { return 'RETAIN' }
    if ($cf.Status -ceq 'CLOSED') {
        $C.FState = 'CLOSED'
    } else {
        $C.FState = 'CLOSE_RAISED'
        if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'F_CLOSE_RAISED' }
        return 'RETAIN'
    }
    # 6.A.3 Q only when positively KNOWN.
    if ($C.QState -ceq 'KNOWN') {
        $cq = Invoke-W1XPort $Ports $C 'CloseRef' @($C.Q)
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if ($cq.Status -ceq 'CLOSED') {
            $C.QState = 'CLOSED'
        } else {
            $C.QState = 'CLOSE_RAISED'
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XCLOSE_RAISED' }
            return 'RETAIN'
        }
    }
    # 6.A.4 A known, never started instance.
    if ($C.PSState -ceq 'ALLOCATED') {
        $ds = Invoke-W1XPort $Ports $C 'DisposeS' @($C.PS)
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if ($ds.Status -ceq 'OK') {
            $C.PSState = 'DISPOSED'
        } else {
            $C.PSState = 'DISPOSE_RAISED'
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'DISPOSE_RAISED' }
            return 'RETAIN'
        }
    }
    # 6.A.5 Assets positively opened.
    foreach ($k in @('BASE', 'S_MAIN', 'ENTRY', 'NS', 'BACKEND')) {
        if (@('OPEN', 'VERIFIED', 'MISMATCH') -ccontains $C.AssetState[$k]) {
            $x = Invoke-W1XPort $Ports $C 'CloseAsset' @($C.Asset[$k])
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if ($x.Status -ceq 'CLOSED') {
                $C.AssetState[$k] = 'CLOSED'
            } else {
                $C.AssetState[$k] = 'CLOSE_RAISED'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'ASSET_CLOSE_RAISED' }
                return 'RETAIN'
            }
        }
    }
    $C.XClose = 'PRE_START'
    return 'RELEASED'
}

function Invoke-W1XPostExit {
    param([hashtable]$Ports, [hashtable]$C)
    # 14.1 Exit code of the SAME instance is mandatory; UNKNOWN retains without release.
    $ec = Invoke-W1XPort $Ports $C 'ExitCode' @($C.PS)
    if ($null -ne $C.FirstControl) { return 'RETAIN' }
    if ($ec.Status -cne 'OK') {
        if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
        return 'RETAIN'
    }
    $C.ExitCode = $ec.Number
    if ($C.ExitCode -ne 0) {
        if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'S_EXIT_CODE' }
    }

    # 14.2 Readings of D 8.3.
    $outFault = $false
    if (@('REFUSED_NO_EFFECT', 'UNKNOWN', 'NOT_ATTEMPTED') -ccontains $C.Xfer) {
        $u = Read-W1XAck $Ports $C
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if ($u.Fault) {
            $outFault = $true
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
        } elseif ($u.Ack -ceq 'ADOPTED' -or $u.Ack -ceq 'REFUSED') {
            $C.Unconfirmed = $true
            if ($u.Extra -gt 0) { $C.OutExtra = $true }
        } elseif ($u.Ack -ceq 'MALFORMED') {
            $C.OutExtra = $true
        }
    }
    if ($C.AckExtra -gt 0) {
        $C.OutExtra = $true
    }
    if (-not $outFault) {
        $b1 = [byte[]]::new(1)
        $po = Invoke-W1XPort $Ports $C 'ReadOut' @($C.Out, $b1, 0, 1)
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if ($po.Status -ceq 'OK' -and $po.Number -eq 1) {
            $C.OutExtra = $true
        } elseif (-not ($po.Status -ceq 'OK' -and $po.Number -eq 0)) {
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
        }
    }
    if ($C.OutExtra) {
        if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'OUT_EXTRA' }
    }
    $b2 = [byte[]]::new(1)
    $pe = Invoke-W1XPort $Ports $C 'ReadErr' @($C.Err, $b2, 0, 1)
    if ($null -ne $C.FirstControl) { return 'RETAIN' }
    if ($pe.Status -ceq 'OK' -and $pe.Number -eq 1) {
        $C.StderrPresent = $true
        if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'STDERR_PRESENT' }
    } elseif (-not ($pe.Status -ceq 'OK' -and $pe.Number -eq 0)) {
        if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'INTERNAL' }
    }

    # 14.3 Tuples by Q in slices; one terminate after the budget, then new slices.
    $slices = 0
    $terminated = $false
    $releasable = $false
    while (-not $releasable) {
        $t = Read-W1XTuple $Ports $C 'Q'
        if ($null -ne $C.FirstControl) { return 'RETAIN' }
        if (-not $t.Valid) {
            if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'POST_QUERY' }
            return 'RETAIN'
        }
        $releasable = Test-W1XReleasable $t
        if ($releasable) {
            $C.PostTotal = $t.Total
            $C.PostActive = $t.Active
            $C.PostMembers = $t.Members
            if ($t.Total -eq 0 -and $C.Xfer -ceq 'ACKED') {
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'POST_EMPTY' }
            }
        } else {
            $slices = $slices + 1
            if ($slices -ge 30) {
                if ($terminated) {
                    return 'RETAIN'
                }
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'POST_ACTIVE' }
                $tj = Invoke-W1XPort $Ports $C 'TerminateJob' @($C.Q)
                if ($null -ne $C.FirstControl) { return 'RETAIN' }
                if ($tj.Status -ceq 'RETURNED') {
                    $C.XTerm = 'RETURNED'
                } else {
                    $C.XTerm = 'RAISED'
                    if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XTERM_RAISED' }
                }
                $terminated = $true
                $slices = 0
            }
            $sl = Invoke-W1XPort $Ports $C 'Sleep' @(500)
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
        }
    }
    $cq = Invoke-W1XPort $Ports $C 'CloseRef' @($C.Q)
    if ($null -ne $C.FirstControl) { return 'RETAIN' }
    if ($cq.Status -ceq 'CLOSED') {
        $C.QState = 'CLOSED'
        $C.XClose = 'POST_S'
    } else {
        $C.QState = 'CLOSE_RAISED'
        if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'XCLOSE_RAISED' }
        return 'RETAIN'
    }

    # 14.4 Dispose of the SAME instance after the exit and the readings, then assets.
    $ds = Invoke-W1XPort $Ports $C 'DisposeS' @($C.PS)
    if ($null -ne $C.FirstControl) { return 'RETAIN' }
    if ($ds.Status -ceq 'OK') {
        $C.PSState = 'DISPOSED'
    } else {
        $C.PSState = 'DISPOSE_RAISED'
        if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'DISPOSE_RAISED' }
        return 'RETAIN'
    }
    foreach ($k in @('BASE', 'S_MAIN', 'ENTRY', 'NS', 'BACKEND')) {
        if (@('OPEN', 'VERIFIED', 'MISMATCH') -ccontains $C.AssetState[$k]) {
            $x = Invoke-W1XPort $Ports $C 'CloseAsset' @($C.Asset[$k])
            if ($null -ne $C.FirstControl) { return 'RETAIN' }
            if ($x.Status -ceq 'CLOSED') {
                $C.AssetState[$k] = 'CLOSED'
            } else {
                $C.AssetState[$k] = 'CLOSE_RAISED'
                if ($C.FirstError -ceq 'NONE') { $C.FirstError = 'ASSET_CLOSE_RAISED' }
                return 'RETAIN'
            }
        }
    }
    return 'RELEASED'
}

function Read-W1XAck {
    param([hashtable]$Ports, [hashtable]$C)
    # Fixed buffer 25; asks only what is missing; stops at the FIRST LF, never waits for EOF.
    $a = @{ Ack = 'MISSING'; Category = $null; Extra = 0; Fault = $false }
    $buf = [byte[]]::new(25)
    $total = 0
    $lf = -1
    $eof = $false
    while ($total -lt 25 -and $lf -lt 0 -and -not $eof -and -not $a.Fault) {
        $want = 25 - $total
        $r = Invoke-W1XPort $Ports $C 'ReadOut' @($C.Out, $buf, $total, $want)
        if ($null -ne $C.FirstControl) {
            return $a
        }
        if ($r.Status -ceq 'OK' -and $r.Number -ge 0 -and $r.Number -le $want) {
            $n = $r.Number
            if ($n -eq 0) {
                $eof = $true
            }
            $i = $total
            while ($i -lt $total + $n -and $lf -lt 0) {
                if ($buf[$i] -eq 10) {
                    $lf = $i
                }
                $i = $i + 1
            }
            $total = $total + $n
        } else {
            $a.Fault = $true
        }
    }
    if ($a.Fault) {
        $a.Ack = 'MALFORMED'
        return $a
    }
    if ($lf -lt 0) {
        if ($total -gt 0) {
            $a.Ack = 'MALFORMED'
        }
        return $a
    }
    $a.Extra = $total - $lf - 1
    $a.Ack = 'MALFORMED'
    $names = @('ADOPTED', 'INPUT', 'HANDLE', 'CONFIG', 'NOT_EMPTY', 'QUERY', 'CONTROL', 'INTERNAL')
    for ($j = 0; $j -lt $names.Count; $j = $j + 1) {
        $text = 'W1XA1 REFUSED ' + $names[$j]
        if ($j -eq 0) {
            $text = 'W1XA1 ADOPTED'
        }
        $expected = [System.Text.Encoding]::ASCII.GetBytes($text)
        $same = $expected.Length -eq $lf
        $k = 0
        while ($same -and $k -lt $lf) {
            if ($expected[$k] -ne $buf[$k]) {
                $same = $false
            }
            $k = $k + 1
        }
        if ($same -and $j -eq 0) {
            $a.Ack = 'ADOPTED'
        } elseif ($same) {
            $a.Ack = 'REFUSED'
            $a.Category = $names[$j]
        }
    }
    return $a
}

function Read-W1XTuple {
    param([hashtable]$Ports, [hashtable]$C, [string]$Which)
    # Complete tuple: QueryCounts then QueryMembers on the same reference, no snapshot claim.
    $t = @{ Valid = $false; Total = $null; Active = $null; Members = $null }
    $ref = $null
    if ($Which -ceq 'F') {
        $ref = $C.F
    } elseif ($Which -ceq 'Q') {
        $ref = $C.Q
    } else {
        return $t
    }
    $rc = Invoke-W1XPort $Ports $C 'QueryCounts' @($ref)
    if ($null -ne $C.FirstControl) {
        return $t
    }
    if ($rc.Status -cne 'OK') {
        return $t
    }
    $total = $rc.Number
    $active = $rc.Number2
    if ($total -lt 0 -or $total -gt 2 -or $active -lt 0 -or $active -gt $total) {
        return $t
    }
    $rm = Invoke-W1XPort $Ports $C 'QueryMembers' @($ref)
    if ($null -ne $C.FirstControl) {
        return $t
    }
    if ($rm.Status -cne 'OK') {
        return $t
    }
    $members = $rm.Number
    if ($members -ne $active) {
        return $t
    }
    $t.Valid = $true
    $t.Total = $total
    $t.Active = $active
    $t.Members = $members
    return $t
}

function Test-W1XReleasable {
    param([hashtable]$Tuple)
    # Releasable tuples (XJ3 8): (0,0,0), (1,0,0) and (2,0,0) only.
    $ok = $Tuple.Valid -eq $true -and $Tuple.Active -eq 0 -and $Tuple.Members -eq 0 -and
        $Tuple.Total -ge 0 -and $Tuple.Total -le 2
    return $ok
}

function Test-W1XLocalPath {
    param([string]$Value)
    # Statically equal to _LOCAL_PATTERN/_PATH_LIMIT of the pinned S main; full match.
    $pattern = '[A-Za-z]:[\\/][^\x00\"\r\n]*'
    $ok = $false
    if ($Value.Length -gt 0 -and $Value.Length -le 1024) {
        $ok = $Value -cmatch ('^(?:' + $pattern + ')\z')
    }
    return $ok
}

function Format-W1XArguments {
    param([string]$SMain, [string]$Application, [string]$Directory)
    # C0 interpreter flags (C0:159-160) and C0 quoting: trailing backslashes doubled (C0:78-82).
    $s = '-I -B -S'
    foreach ($v in @($SMain, $Application, $Directory)) {
        $n = 0
        $i = $v.Length - 1
        while ($i -ge 0 -and $v[$i] -ceq '\') {
            $n = $n + 1
            $i = $i - 1
        }
        $tail = ''
        $k = 0
        while ($k -lt $n) {
            $tail = $tail + '\'
            $k = $k + 1
        }
        $s = $s + ' "' + $v + $tail + '"'
    }
    return $s
}

function New-W1XRecord {
    param([hashtable]$C)
    $xclose = $C.XClose
    $xjob = 1
    if ($xclose -ceq 'NO_JOB') {
        $xjob = 0
    }
    $sStart = 'NONE'
    if ($C.Start -ceq 'POSITIVE') {
        $sStart = 'TRUE'
    }
    $sExit = 'NONE'
    if ($sStart -ceq 'TRUE' -and $C.Exited) {
        $sExit = 'NATURAL'
        if ($C.Fallback) {
            $sExit = 'FALLBACK'
        }
    }
    $fallback = 0
    if ($C.Fallback) {
        $fallback = 1
    }
    $disposed = 0
    if ($C.PSState -ceq 'DISPOSED') {
        $disposed = 1
    }
    $assets = 1
    foreach ($k in @('BASE', 'S_MAIN', 'ENTRY', 'NS', 'BACKEND')) {
        if (@('NONE', 'CLOSED') -cnotcontains $C.AssetState[$k]) {
            $assets = 0
        }
    }
    # Status selection (D4 7.C).
    $status = 'FAIL'
    if ($xclose -ceq 'NO_JOB' -or $xclose -ceq 'PRE_START') {
        $status = 'REFUSED'
    } else {
        $postOk = $null -ne $C.PostTotal -and $C.PostTotal -ge 1 -and $C.PostTotal -le 2 -and
            $C.PostActive -eq 0 -and $C.PostMembers -eq 0
        $common = $xjob -eq 1 -and $C.Pre -ceq 'OK' -and $sStart -ceq 'TRUE' -and $C.Xfer -ceq 'ACKED' -and
            $C.Ack -ceq 'ADOPTED' -and $postOk -and $C.XTerm -ceq 'NOT_REQUESTED' -and
            $xclose -ceq 'POST_S' -and $disposed -eq 1 -and $assets -eq 1
        $codeKnown = $null -ne $C.ExitCode
        if ($common -and $C.FirstError -ceq 'NONE' -and $sExit -ceq 'NATURAL' -and $codeKnown -and
            $C.ExitCode -eq 0 -and $fallback -eq 0) {
            $status = 'PASS'
        } elseif ($common -and $C.FirstError -ceq 'S_EXIT_FALLBACK' -and $sExit -ceq 'FALLBACK' -and
            $fallback -eq 1 -and $codeKnown) {
            $status = 'FORCED'
        } elseif ($C.Xfer -ceq 'UNKNOWN' -or $C.Ack -ceq 'MISSING' -or $C.Ack -ceq 'MALFORMED') {
            $status = 'UNKNOWN'
        }
    }
    $rec = [ordered]@{
        kind = 'W1XJ1'
        status = $status
        error = $C.FirstError
        xjob = $xjob
        pre = $C.Pre
        s_start = $sStart
        xfer = $C.Xfer
        ack = $C.Ack
        s_exit = $sExit
        s_code = $C.ExitCode
        fallback = $fallback
        run = $C.Run
        post_total = $C.PostTotal
        post_active = $C.PostActive
        post_members = $C.PostMembers
        xterm = $C.XTerm
        xclose = $xclose
        disposed = $disposed
        assets_closed = $assets
        descendants = 'UNKNOWN'
        gates = 'OPEN'
    }
    return $rec
}

function Test-W1XRecordCoherence {
    param([System.Collections.Specialized.OrderedDictionary]$Record)
    # Mandatory coherence of XJ3 10; an incoherent record is a bug and is never emitted.
    $ok = $Record.Count -eq 21 -and $Record.kind -ceq 'W1XJ1' -and $Record.descendants -ceq 'UNKNOWN' -and
        $Record.gates -ceq 'OPEN'
    $x = $Record.xclose
    $postNull = $null -eq $Record.post_total -and $null -eq $Record.post_active -and $null -eq $Record.post_members
    $postInt = $null -ne $Record.post_total -and $null -ne $Record.post_active -and $null -ne $Record.post_members
    if (-not ($postNull -or $postInt)) {
        $ok = $false
    }
    $quiet = $Record.s_start -ceq 'NONE' -and $Record.xfer -ceq 'NOT_ATTEMPTED' -and $Record.ack -ceq 'NONE' -and
        $Record.run -ceq 'NOT_RUN' -and $postNull -and $Record.xterm -ceq 'NOT_REQUESTED'
    if ($x -ceq 'NO_JOB') {
        if (-not ($Record.xjob -eq 0 -and $Record.pre -ceq 'NOT_RUN' -and $quiet)) {
            $ok = $false
        }
    } elseif ($x -ceq 'PRE_START') {
        if (-not ($Record.xjob -eq 1 -and $quiet)) {
            $ok = $false
        }
    } elseif ($x -ceq 'POST_S') {
        $exitOk = $Record.s_exit -ceq 'NATURAL' -or $Record.s_exit -ceq 'FALLBACK'
        $tupleOk = $postInt -and $Record.post_active -eq 0 -and $Record.post_members -eq 0 -and
            $Record.post_total -ge 0 -and $Record.post_total -le 2
        if (-not ($Record.xjob -eq 1 -and $Record.s_start -ceq 'TRUE' -and $exitOk -and
            $null -ne $Record.s_code -and $tupleOk)) {
            $ok = $false
        }
    } else {
        $ok = $false
    }
    if ($Record.xjob -eq 0 -and $x -cne 'NO_JOB') {
        $ok = $false
    }
    if ($Record.s_start -ceq 'TRUE' -and $x -cne 'POST_S') {
        $ok = $false
    }
    if ($Record.s_start -ceq 'NONE' -and -not ($Record.s_exit -ceq 'NONE' -and $null -eq $Record.s_code)) {
        $ok = $false
    }
    if ($Record.xfer -cne 'ACKED' -and $Record.ack -ceq 'ADOPTED') {
        $ok = $false
    }
    $isFallback = $Record.s_exit -ceq 'FALLBACK'
    $hasFallback = $Record.fallback -eq 1
    if ($isFallback -ne $hasFallback) {
        $ok = $false
    }
    $refused = $x -ceq 'NO_JOB' -or $x -ceq 'PRE_START'
    $isRefused = $Record.status -ceq 'REFUSED'
    if ($isRefused -ne $refused) {
        $ok = $false
    }
    return $ok
}

function ConvertTo-W1XRecordLine {
    param([System.Collections.Specialized.OrderedDictionary]$Record)
    $line = ConvertTo-Json -InputObject $Record -Compress
    return $line
}

Invoke-W1XHostEntry -BaseExecutable $BaseExecutable -BaseSha256 $BaseSha256 -BaseSizeBytes $BaseSizeBytes
