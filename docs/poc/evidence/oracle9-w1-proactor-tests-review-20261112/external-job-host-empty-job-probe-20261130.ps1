# Disposable QA probe: H binding on ONE fresh anonymous EMPTY job (contract
# external-job-host-empty-job-contract-20261130.md). Run by the reviewer in a NEW Windows
# PowerShell session without profile. Not a product script, not a test of S, P, C or R1.
#
# It captures the published host bytes once, checks the pinned SHA-256 and the AST, and only then
# turns NINE port bodies of the published Ports map into script blocks: BindNative, CreateJob,
# ConfigureJob, QueryConfig, QueryCounts, QueryMembers, DeriveQ, TerminateJob, CloseRef. The host
# script, its param block, entry, logic and every other port are never evaluated. The compiler and
# layout guard are the ones inside BindNative; this script defines no type and no PInvoke itself.
# There is no path to create or associate processes, obtain external references or derive C.
#
# Sequence (no retry; the first unexpected result stops WITHOUT any further effect):
#   BindNative OK; CreateJob OK (F); ConfigureJob(F) OK; QueryConfig(F) MATCH; inventory(F) 0,0,0;
#   DeriveQ OK (Q); QueryConfig(Q) MATCH; inventory(Q) 0,0,0; ConfigureJob(Q) FAILED;
#   CloseRef(F) CLOSED; QueryConfig(Q) MATCH; inventory(Q) 0,0,0; TerminateJob(Q) RETURNED;
#   inventory(Q) 0,0,0; CloseRef(Q) CLOSED.
# ConfigureJob(Q) FAILED is only the refusal of that operation; it is NOT a measured access mask.
# Ending the process is not a cleanup claim. -DigestControl replaces the expected digest by a fixed
# wrong constant and must stop as REFUSED/DIGEST before parsing, compilation or any native effect.
#
# Output: ONE ASCII JSON line (<= 512 bytes with LF) with closed tokens only; no handle, PID, path
# or exception text. Exit 0 only for PASS, or for the expected digest control refusal.
# Author: Claude2 (session 51ea0d85), claude-opus-5-5/medium.
# Senff policy: AI-generated code requires human and security review before use or merge.
param(
    [switch]$DigestControl
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$HostPin = 'b6382d4979bf399e76735a37070da33df4767e9f9c097c0b7ef218aa4faacd94'
$HostBytes = 80407
$ControlDigest = '0000000000000000000000000000000000000000000000000000000000000000'
$Selected = @(
    'BindNative', 'CreateJob', 'ConfigureJob', 'QueryConfig', 'QueryCounts', 'QueryMembers',
    'DeriveQ', 'TerminateJob', 'CloseRef'
)
$JobRefType = 'Maskgw.W1.ExternalJobHostBindingV1.JobRef'

$Mode = 'POSITIVE'
if ($DigestControl) { $Mode = 'DIGEST_CONTROL' }
$Facts = New-Object System.Collections.Generic.List[string]
$PortCalls = 0
$Bodies = @{}

function Stop-Probe([string]$Status, [string]$Step) {
    $record = [ordered]@{
        kind = 'W1H_EMPTY_JOB_PROBE_V1'
        mode = $Mode
        status = $Status
        step = $Step
        ports = $PortCalls
        facts = @($Facts)
    }
    $line = ConvertTo-Json -InputObject $record -Compress
    if ($line.Length -gt 511) {
        $line = '{"kind":"W1H_EMPTY_JOB_PROBE_V1","status":"UNKNOWN","step":"OUTPUT"}'
        $Status = 'UNKNOWN'
    }
    [Console]::Out.Write($line + "`n")
    [Console]::Out.Flush()
    $code = 1
    if ($Status -ceq 'PASS' -and $Mode -ceq 'POSITIVE') { $code = 0 }
    if ($Status -ceq 'REFUSED' -and $Step -ceq 'DIGEST' -and $Mode -ceq 'DIGEST_CONTROL') { $code = 0 }
    exit $code
}

# ---------------------------------------------------------------- source capture and checks

$hostPath = Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'oracle9_w1_external_job_host.ps1'
$bytes = $null
try {
    $bytes = [System.IO.File]::ReadAllBytes($hostPath)  # the ONE capture
} catch {
    Stop-Probe 'REFUSED' 'SOURCE_READ'
}
$sha = [System.Security.Cryptography.SHA256]::Create()
try {
    $digest = [System.BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '').ToLowerInvariant()
} finally {
    $sha.Dispose()
}
if ($digest -cne $HostPin -or $bytes.Length -ne $HostBytes) {
    Stop-Probe 'REFUSED' 'SOURCE_PIN'
}
$Facts.Add('SOURCE_PIN_MATCH')
$expected = $HostPin
if ($DigestControl) { $expected = $ControlDigest }
if ($digest -cne $expected) {
    $Facts.Add('DIGEST_REFUSED')
    Stop-Probe 'REFUSED' 'DIGEST'
}

$text = $null
try {
    $text = (New-Object System.Text.UTF8Encoding($false, $true)).GetString($bytes)
} catch {
    Stop-Probe 'REFUSED' 'UTF8'
}
$tokens = $null
$errors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseInput($text, [ref]$tokens, [ref]$errors)
if ($errors.Count -ne 0) { Stop-Probe 'REFUSED' 'PARSE' }

$entries = @($ast.EndBlock.Statements | Where-Object {
        $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $_.Name -ceq 'Invoke-W1XHostEntry'
    })
if ($entries.Count -ne 1) { Stop-Probe 'REFUSED' 'AST_ENTRY' }
$maps = @($entries[0].Body.EndBlock.Statements | Where-Object {
        $_ -is [System.Management.Automation.Language.AssignmentStatementAst] -and
        $_.Left -is [System.Management.Automation.Language.VariableExpressionAst] -and
        $_.Left.VariablePath.UserPath -ceq 'Ports'
    })
if ($maps.Count -ne 1) { Stop-Probe 'REFUSED' 'AST_PORTS' }
$right = $maps[0].Right
if ($right -is [System.Management.Automation.Language.PipelineAst] -and $right.PipelineElements.Count -eq 1) {
    $right = $right.PipelineElements[0]
}
if (-not ($right -is [System.Management.Automation.Language.CommandExpressionAst] -and
        $right.Expression -is [System.Management.Automation.Language.HashtableAst])) {
    Stop-Probe 'REFUSED' 'AST_PORTS'
}
$pairs = $right.Expression.KeyValuePairs
$seen = @{}
foreach ($pair in $pairs) {
    if (-not ($pair.Item1 -is [System.Management.Automation.Language.StringConstantExpressionAst])) {
        Stop-Probe 'REFUSED' 'AST_KEYS'
    }
    $key = $pair.Item1.Value
    if ($seen.ContainsKey($key)) { Stop-Probe 'REFUSED' 'AST_KEYS' }
    $seen[$key] = $true
    if ($Selected -ccontains $key) {
        $value = $pair.Item2
        if ($value -is [System.Management.Automation.Language.PipelineAst] -and $value.PipelineElements.Count -eq 1) {
            $value = $value.PipelineElements[0]
        }
        if (-not ($value -is [System.Management.Automation.Language.CommandExpressionAst] -and
                $value.Expression -is [System.Management.Automation.Language.ScriptBlockExpressionAst])) {
            Stop-Probe 'REFUSED' 'AST_BODY'
        }
        $exits = @($value.Expression.FindAll({ param($n) $n -is [System.Management.Automation.Language.ExitStatementAst] }, $true))
        if ($exits.Count -ne 0) { Stop-Probe 'REFUSED' 'AST_BODY' }
        $Bodies[$key] = $value.Expression.ScriptBlock
    }
}
if ($seen.Count -ne 31) { Stop-Probe 'REFUSED' 'AST_KEYS' }
foreach ($name in $Selected) {
    if (-not $Bodies.ContainsKey($name)) { Stop-Probe 'REFUSED' 'AST_BODY' }
}
$Facts.Add('AST_OK')
# Only now, and only for the nine allowlisted bodies: script blocks from the SAME parsed bytes.
foreach ($name in $Selected) {
    $Bodies[$name] = $Bodies[$name].GetScriptBlock()
}

# ---------------------------------------------------------------- port calls

function Invoke-ProbePort([string]$Name, [object[]]$Arguments) {
    # Returns the exact carrier, or 'FAULT' / 'CONTROL' / 'INVALID'. Exception text is discarded.
    $script:PortCalls = $script:PortCalls + 1
    $raw = $null
    try {
        $raw = & $Bodies[$Name] @Arguments
    } catch {
        return 'FAULT'
    }
    if ($null -eq $raw -or $raw.GetType() -ne [hashtable] -or $raw.Count -ne 4 -or
        -not ($raw.ContainsKey('Status') -and $raw.ContainsKey('Ref') -and $raw.ContainsKey('Number') -and
            $raw.ContainsKey('Number2'))) {
        return 'INVALID'
    }
    if ($null -eq $raw.Status -or $raw.Status.GetType() -ne [string]) { return 'INVALID' }
    if ($raw.Status -ceq 'CONTROL') { return 'CONTROL' }
    return $raw
}

function Test-Carrier($R, [string]$Status, [string]$RefKind, [string]$N1, [string]$N2) {
    if ($R -isnot [hashtable] -or $R.Status -cne $Status) { return $false }
    if ($RefKind -ceq 'JOBREF') {
        if ($null -eq $R.Ref -or $R.Ref.GetType().FullName -cne $JobRefType) { return $false }
    } elseif ($null -ne $R.Ref) {
        return $false
    }
    foreach ($pair in @(@($R.Number, $N1), @($R.Number2, $N2))) {
        if ($pair[1] -ceq 'INT') {
            if ($null -eq $pair[0] -or $pair[0].GetType() -ne [int]) { return $false }
        } elseif ($null -ne $pair[0]) {
            return $false
        }
    }
    return $true
}

function Stop-Unexpected($R, [string]$Step) {
    # A string result is uncertain (exception, CONTROL or invalid form); a carrier is a definite
    # unexpected result. Either way: stop now, no new effect, no cleanup claim.
    if ($R -is [string]) {
        $Facts.Add($Step + '_' + $R)
        Stop-Probe 'UNKNOWN' $Step
    }
    $Facts.Add($Step + '_UNEXPECTED')
    Stop-Probe 'FAIL' $Step
}

function Assert-Empty($Job, [string]$Step) {
    # Inventory guard (0,0,0): two positive returns with exact integers.
    $c = Invoke-ProbePort 'QueryCounts' @($Job)
    if (-not (Test-Carrier $c 'OK' 'NONE' 'INT' 'INT')) { Stop-Unexpected $c ($Step + '_COUNTS') }
    if ($c.Number -ne 0 -or $c.Number2 -ne 0) {
        $Facts.Add($Step + '_NOT_EMPTY')
        Stop-Probe 'FAIL' ($Step + '_COUNTS')
    }
    $m = Invoke-ProbePort 'QueryMembers' @($Job)
    if (-not (Test-Carrier $m 'OK' 'NONE' 'INT' 'NONE')) { Stop-Unexpected $m ($Step + '_MEMBERS') }
    if ($m.Number -ne 0) {
        $Facts.Add($Step + '_NOT_EMPTY')
        Stop-Probe 'FAIL' ($Step + '_MEMBERS')
    }
    $Facts.Add($Step + '_EMPTY')
}

# ---------------------------------------------------------------- the sequence

$r = Invoke-ProbePort 'BindNative' @()
if (-not (Test-Carrier $r 'OK' 'NONE' 'NONE' 'NONE')) { Stop-Unexpected $r 'BIND' }
$Facts.Add('BIND_OK')

$r = Invoke-ProbePort 'CreateJob' @()
if (-not (Test-Carrier $r 'OK' 'JOBREF' 'NONE' 'NONE')) { Stop-Unexpected $r 'F_CREATE' }
$F = $r.Ref  # retained by identity before the next port
$Facts.Add('F_CREATED')

$r = Invoke-ProbePort 'ConfigureJob' @($F)
if (-not (Test-Carrier $r 'OK' 'NONE' 'NONE' 'NONE')) { Stop-Unexpected $r 'F_CONFIG' }
$Facts.Add('F_CONFIG_OK')

$r = Invoke-ProbePort 'QueryConfig' @($F)
if (-not (Test-Carrier $r 'MATCH' 'NONE' 'NONE' 'NONE')) { Stop-Unexpected $r 'F_QUERY' }
$Facts.Add('F_MATCH')
Assert-Empty $F 'F'

$r = Invoke-ProbePort 'DeriveQ' @($F)
if (-not (Test-Carrier $r 'OK' 'JOBREF' 'NONE' 'NONE')) { Stop-Unexpected $r 'Q_DERIVE' }
$Q = $r.Ref  # retained by identity before the next port
$Facts.Add('Q_DERIVED')

$r = Invoke-ProbePort 'QueryConfig' @($Q)
if (-not (Test-Carrier $r 'MATCH' 'NONE' 'NONE' 'NONE')) { Stop-Unexpected $r 'Q_QUERY' }
$Facts.Add('Q_MATCH')
Assert-Empty $Q 'Q'

# Negative control on the SAME empty job with the SAME configuration: only FAILED counts.
$r = Invoke-ProbePort 'ConfigureJob' @($Q)
if (-not (Test-Carrier $r 'FAILED' 'NONE' 'NONE' 'NONE')) { Stop-Unexpected $r 'Q_CONFIG' }
$Facts.Add('Q_CONFIG_DENIED')

$r = Invoke-ProbePort 'CloseRef' @($F)
if (-not (Test-Carrier $r 'CLOSED' 'NONE' 'NONE' 'NONE')) { Stop-Unexpected $r 'F_CLOSE' }
$F = $null  # closed: never used again
$Facts.Add('F_CLOSED')

$r = Invoke-ProbePort 'QueryConfig' @($Q)
if (-not (Test-Carrier $r 'MATCH' 'NONE' 'NONE' 'NONE')) { Stop-Unexpected $r 'Q2_QUERY' }
$Facts.Add('Q2_MATCH')
Assert-Empty $Q 'Q2'

# One attempt only, and only after the positive empty inventory above.
$r = Invoke-ProbePort 'TerminateJob' @($Q)
if (-not (Test-Carrier $r 'RETURNED' 'NONE' 'NONE' 'NONE')) { Stop-Unexpected $r 'Q_TERMINATE' }
$Facts.Add('Q_TERMINATE_RETURNED')
Assert-Empty $Q 'Q3'

$r = Invoke-ProbePort 'CloseRef' @($Q)
if (-not (Test-Carrier $r 'CLOSED' 'NONE' 'NONE' 'NONE')) { Stop-Unexpected $r 'Q_CLOSE' }
$Q = $null
$Facts.Add('Q_CLOSED')

Stop-Probe 'PASS' 'DONE'
