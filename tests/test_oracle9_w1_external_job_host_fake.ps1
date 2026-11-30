using namespace System.Management.Automation.Language
# First fake oracles for the specific external-job host H (D4 under HD-R1..HD-R4, NH3, XJ3).
#
# Contract for the FUTURE docs/poc/oracle9_w1_external_job_host.ps1, which stays ABSENT until
# the root reads every oracle and freezes a measured RED. Windows PowerShell 5.1 Desktop, no
# Pester, no dependency. The future host bytes are read ONCE, their SHA-256 is printed as
# capture evidence (no expected future hash exists here), the SAME decoded text is parsed and
# the 13 logic functions are extracted from it. param, entry, defaults and the final call are
# never evaluated; no Add-Type, P/Invoke, Process, C0 or real engine stop is ever executed.
# Logic is exercised through deterministic fake ports; CONTROL is the closed four-key fake
# result with a non-null opaque object.
#
# Case kinds: SANITY cases test this file's checker/fakes on inert TEXT fixtures and synthetic
# values (they run with or without the source). SOURCE cases fail with SOURCE_ABSENT while the
# host is absent. Each case has a unique name and isolated accounting.
#
# Interpretations fixed here for root review (not stated verbatim by D4): positional calls
# New-W1XCustody(); Invoke-W1XHostLogic(Ports, C, Application, Directory);
# Invoke-W1XPort(Ports, C, Name, Arguments); single positional argument for
# Test-W1XLocalPath, Test-W1XReleasable, Test-W1XRecordCoherence; ports receive positional
# arguments in the D4 section 6 order; FirstFault is the thrown exception object; S main path
# = Directory + '\' + pinned name with C0 interpreter flags and C0 quoting.
#
# Author: Claude2 (session 51ea0d85), claude-opus-5-5/medium.

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot = Split-Path -Parent $PSScriptRoot
$HostPath = Join-Path $RepoRoot 'docs\poc\oracle9_w1_external_job_host.ps1'
$SMainPath = Join-Path $RepoRoot 'docs\poc\oracle9_w1_external_job_s_main.py'
$C0HostPath = Join-Path $RepoRoot 'docs\poc\oracle9_w1_supervisor_c0_host.ps1'
$SMainSha = '9ef5a21eec69e4f1ccbccd94569e624a00cf9d2bfe36139e8bd687ea9c45496e'
$C0HostShaPrefix = 'c695a68b'
$C0HostSha = 'c695a68b6b3ea4b81ff5ab64249039f948ce9080288c81d81706f8c94bde810d'  # HT-R1 item 4
$SMainName = 'oracle9_w1_external_job_s_main.py'
$FakeApp = 'C:\w1fake\base\py.exe'
$FakeDir = 'C:\w1fake\host'

$EntryName = 'Invoke-W1XHostEntry'
$LogicNames = @(
    'New-W1XCustody', 'Invoke-W1XPort', 'Invoke-W1XHostLogic', 'Invoke-W1XPreStartRelease',
    'Invoke-W1XPostExit', 'Read-W1XAck', 'Read-W1XTuple', 'Test-W1XReleasable',
    'Test-W1XLocalPath', 'Format-W1XArguments', 'New-W1XRecord', 'Test-W1XRecordCoherence',
    'ConvertTo-W1XRecordLine'
)
$RecordKeys = @(
    'kind', 'status', 'error', 'xjob', 'pre', 's_start', 'xfer', 'ack', 's_exit', 's_code',
    'fallback', 'run', 'post_total', 'post_active', 'post_members', 'xterm', 'xclose',
    'disposed', 'assets_closed', 'descendants', 'gates'
)
$CustodyDefaults = [ordered]@{
    Bind = 'NONE'; F = $null; Q = $null; FState = 'NONE'; QState = 'NONE'; Pre = 'NOT_RUN'
    PS = $null; PSState = 'NONE'; Start = 'NEVER_ATTEMPTED'; In = $null; Out = $null
    Err = $null; Streams = 'NONE'; InState = 'NONE'; CValue = $null
    CState = 'NOT_ATTEMPTED'; Xfer = 'NOT_ATTEMPTED'; Ack = 'NONE'; AckExtra = 0
    Unconfirmed = $false; Exited = $false; ExitCode = $null; Fallback = $false
    Run = 'NOT_RUN'; PostTotal = $null; PostActive = $null; PostMembers = $null
    XTerm = 'NOT_REQUESTED'; XClose = $null; OutExtra = $false; StderrPresent = $false
    FirstError = 'NONE'; FirstFault = $null; FirstControl = $null
}
$AssetKinds = @('BASE', 'S_MAIN', 'ENTRY', 'NS', 'BACKEND')
$EffectPorts = @(
    'OpenAsset', 'VerifyAsset', 'CloseAsset', 'BindNative', 'CreateJob', 'ConfigureJob',
    'DeriveQ', 'DeriveC', 'TerminateJob', 'CloseRef', 'NewProcess', 'ConfigureProcess',
    'StartS', 'Associated', 'CaptureIn', 'CaptureOut', 'CaptureErr', 'KillS', 'DisposeS',
    'WriteIn', 'FlushIn', 'CloseIn', 'EmitRecord'
)
$AllPorts = $EffectPorts + @(
    'Sleep', 'QueryConfig', 'QueryCounts', 'QueryMembers', 'WaitExit', 'ExitCode', 'ReadOut',
    'ReadErr'
)
$RefMembers = @('F', 'Q', 'PS', 'In', 'Out', 'Err', 'FirstFault', 'FirstControl')
$AllowedTypes = @(
    'hashtable', 'string', 'bool', 'int', 'UInt64', 'long', 'byte[]', 'object', 'object[]',
    'void', 'System.Text.Encoding', 'System.Collections.Specialized.OrderedDictionary'
)

# ---------------------------------------------------------------- case accounting

$Results = New-Object System.Collections.Generic.List[object]
$SeenCases = @{}

function Register-Case([string]$Name, [bool]$Sanity, [scriptblock]$Body) {
    if ($SeenCases.ContainsKey($Name)) { throw "DUPLICATE_CASE $Name" }
    $SeenCases[$Name] = $true
    $ok = $false
    $reason = ''
    try {
        $null = & $Body
        $ok = $true
    } catch {
        $reason = ($_.Exception.Message -replace '[\r\n]+', ' ')
    }
    $Results.Add([pscustomobject]@{ Name = $Name; Sanity = $Sanity; Ok = $ok })
    if ($ok) {
        [Console]::Out.WriteLine("CASE $Name PASS")
    } else {
        [Console]::Out.WriteLine("CASE $Name FAIL $reason")
    }
}

function Assert-True($Condition, [string]$Message) {
    if (-not $Condition) { throw "ASSERT $Message" }
}

function Test-ExactType($Value, [type]$Type) {
    return ($null -ne $Value -and $Value.GetType() -eq $Type)
}

function Test-ExactCarrier($Value, [type]$Type, [string[]]$Keys) {
    if (-not (Test-ExactType $Value $Type)) { return $false }
    if ($Value.Count -ne $Keys.Count) { return $false }
    foreach ($k in $Keys) {
        if (-not $Value.Contains($k)) { return $false }
    }
    return $true
}

function Test-Same($A, $B) {
    return ($null -ne $A -and $null -ne $B -and [object]::ReferenceEquals($A, $B))
}

# ---------------------------------------------------------------- single source capture

$SourceText = $null
$SourceState = 'SOURCE_ABSENT'
$SourceSha = 'ABSENT'
if ([System.IO.File]::Exists($HostPath)) {
    try {
        $captured = [System.IO.File]::ReadAllBytes($HostPath)
        $hasher = [System.Security.Cryptography.SHA256]::Create()
        try {
            $SourceSha = (($hasher.ComputeHash($captured) | ForEach-Object { $_.ToString('x2') }) -join '')
        } finally {
            $hasher.Dispose()
        }
        $strict = New-Object System.Text.UTF8Encoding($false, $true)
        $SourceText = $strict.GetString($captured)
        if ($SourceText.Length -gt 0 -and [int]$SourceText[0] -eq 0xFEFF) {
            $SourceText = $SourceText.Substring(1)
        }
        $SourceState = 'CAPTURED'
    } catch {
        $SourceText = $null
        $SourceState = 'SOURCE_CAPTURE_FAILED'
    }
}
[Console]::Out.WriteLine('SOURCE_SHA256=' + $SourceSha)

$SourceAst = $null
# Never pre-extracted: evaluable definitions only come from Get-W1XCheckedDefinitions, which
# validates the SAME captured text first (HT-R1 item 2). The variable is kept for the frozen
# regression cases, which set it locally; no invocation helper reads it.
$SourceDefinitions = $null
if ($null -ne $SourceText) {
    $tk = $null
    $pe = $null
    $SourceAst = [Parser]::ParseInput($SourceText, [ref]$tk, [ref]$pe)
    if ($pe.Count -gt 0) {
        $SourceState = 'SOURCE_PARSE_FAILED'
    }
}

function Require-Source {
    if ($SourceState -ne 'CAPTURED') { throw $SourceState }
}

function Get-W1XCheckedDefinitions {
    # Fail-closed barrier shared by BOTH invocation surfaces. It reads the captured text
    # visible to the caller ($SourceState/$SourceText), runs the full checker on that SAME
    # text, and only then re-parses it and extracts the 13 logic extents. Nothing is turned
    # into a ScriptBlock before this returns; param, entry, defaults and the final call are
    # never extracted.
    if ($SourceState -ne 'CAPTURED' -or $null -eq $SourceText) {
        if ($SourceState -ne 'CAPTURED') { throw $SourceState }
        throw 'SOURCE_ABSENT'
    }
    $checked = [string]$SourceText
    $violations = Get-W1XViolations $checked
    if ($violations.Count -gt 0) { throw 'SOURCE_REJECTED' }
    $tk2 = $null
    $pe2 = $null
    $ast = [Parser]::ParseInput($checked, [ref]$tk2, [ref]$pe2)
    if ($pe2.Count -gt 0) { throw 'SOURCE_REJECTED' }
    $parts = New-Object System.Collections.Generic.List[string]
    foreach ($st in $ast.EndBlock.Statements) {
        if ($st -is [FunctionDefinitionAst] -and $LogicNames -contains $st.Name) {
            $parts.Add($st.Extent.Text)
        }
    }
    if ($parts.Count -ne $LogicNames.Count) { throw 'SOURCE_REJECTED' }
    return ($parts -join "`n`n")
}

# ---------------------------------------------------------------- the specific AST checker

function Get-FunctionDefs($Ast) {
    $found = New-Object System.Collections.Generic.List[object]
    foreach ($st in $Ast.EndBlock.Statements) {
        if ($st -is [FunctionDefinitionAst]) { $found.Add($st) }
    }
    return ,$found
}

function Get-MemberName($Node) {
    if ($Node.Member -is [StringConstantExpressionAst]) { return $Node.Member.Value }
    return ''
}

function Test-IsCVar($Node) {
    return ($Node -is [VariableExpressionAst] -and $Node.VariablePath.UserPath -eq 'C')
}

function Test-IsNullVar($Node) {
    return ($Node -is [VariableExpressionAst] -and $Node.VariablePath.UserPath -eq 'null')
}

function Test-IsAssetSlot($Node) {
    return ($Node -is [MemberExpressionAst] -and -not ($Node -is [InvokeMemberExpressionAst]) -and
        (Test-IsCVar $Node.Expression) -and (Get-MemberName $Node) -eq 'Asset')
}

function Test-RefSlotDirect($Node) {
    if ($Node -is [InvokeMemberExpressionAst]) { return $false }
    if ($Node -is [MemberExpressionAst]) {
        $m = Get-MemberName $Node
        if ($m -eq 'Ref') { return $true }
        if ((Test-IsCVar $Node.Expression) -and $RefMembers -contains $m) { return $true }
        if (Test-IsAssetSlot $Node.Expression) { return $true }
        return $false
    }
    if ($Node -is [IndexExpressionAst]) { return (Test-IsAssetSlot $Node.Target) }
    return $false
}

function Get-SingleElement($Statement) {
    # Measured real shapes (HT-R1 item 1): an assignment Right, a condition or an exit/return
    # pipeline is EITHER a CommandExpressionAst directly OR a one-element PipelineAst. Anything
    # else (a multi-element pipeline) returns $null and stays a violation.
    if ($Statement -is [CommandExpressionAst] -or $Statement -is [CommandAst]) { return $Statement }
    if ($Statement -is [PipelineAst] -and $Statement.PipelineElements.Count -eq 1) {
        return $Statement.PipelineElements[0]
    }
    return $null
}

function Get-AssignedExpression($Assign) {
    $el = Get-SingleElement $Assign.Right
    if ($el -is [CommandExpressionAst]) { return $el.Expression }
    return $null
}

function Get-RefAliases($Function) {
    # Local aliases of references: direct slots and, transitively, aliases of aliases. An alias
    # may be held and passed to a port; any probing/conversion of it is still REF_USE.
    $names = New-Object System.Collections.Generic.List[string]
    $assigns = @($Function.Body.FindAll({ param($n) $n -is [AssignmentStatementAst] }, $true))
    $changed = $true
    while ($changed) {
        $changed = $false
        foreach ($a in $assigns) {
            if (-not ($a.Left -is [VariableExpressionAst])) { continue }
            $name = $a.Left.VariablePath.UserPath
            if ($name -eq 'null' -or $names -contains $name) { continue }
            $e = Get-AssignedExpression $a
            $isRef = (Test-RefSlotDirect $e) -or ($e -is [VariableExpressionAst] -and $names -contains $e.VariablePath.UserPath)
            if ($isRef) {
                $names.Add($name)
                $changed = $true
            }
        }
    }
    return ,$names
}

function Test-RefSlot($Node, $Aliases) {
    if ($Node -is [VariableExpressionAst]) {
        return ($Aliases -contains $Node.VariablePath.UserPath)
    }
    return (Test-RefSlotDirect $Node)
}

function Test-RefContext($Node) {
    $p = $Node.Parent
    if ($p -is [AssignmentStatementAst]) { return [object]::ReferenceEquals($p.Left, $Node) }
    if ($p -is [BinaryExpressionAst]) {
        $eq = @('Ieq', 'Ine', 'Ceq', 'Cne')
        return ($eq -contains $p.Operator.ToString() -and
            [object]::ReferenceEquals($p.Right, $Node) -and (Test-IsNullVar $p.Left))
    }
    if ($p -is [CommandExpressionAst] -and $p.Parent -is [AssignmentStatementAst] -and
        [object]::ReferenceEquals($p.Parent.Right, $p)) {
        return $true
    }
    if ($p -is [CommandExpressionAst] -and $p.Parent -is [PipelineAst] -and
        $p.Parent.PipelineElements.Count -eq 1 -and $p.Parent.Parent -is [AssignmentStatementAst]) {
        return $true
    }
    $a = $p
    while ($a -is [ArrayLiteralAst] -or $a -is [CommandExpressionAst] -or $a -is [PipelineAst] -or
        $a -is [StatementBlockAst] -or $a -is [ArrayExpressionAst] -or $a -is [ParenExpressionAst]) {
        $a = $a.Parent
    }
    return ($a -is [CommandAst] -and $a.GetCommandName() -eq 'Invoke-W1XPort')
}

function Test-MandatoryAttribute($Attr) {
    if ($Attr.TypeName.Name -ne 'Parameter') { return $false }
    if ($Attr.PositionalArguments.Count -ne 0 -or $Attr.NamedArguments.Count -ne 1) { return $false }
    $na = $Attr.NamedArguments[0]
    return ($na.ArgumentName -eq 'Mandatory' -and $null -ne $na.Argument -and
        $na.Argument.Extent.Text -eq '$true')
}

function Add-TopLevelViolations($Ast, $V) {
    if ($null -ne $Ast.ScriptRequirements) { $V.Add('REQUIRES') }
    if ($Ast.UsingStatements.Count -gt 0) { $V.Add('USING') }
    if ($null -ne $Ast.BeginBlock -or $null -ne $Ast.ProcessBlock -or $null -ne $Ast.DynamicParamBlock) {
        $V.Add('TOP_BLOCKS')
    }
    $pb = $Ast.ParamBlock
    $expected = @(@('BaseExecutable', 'string'), @('BaseSha256', 'string'), @('BaseSizeBytes', 'long'))
    if ($null -eq $pb) {
        $V.Add('PARAM_MISSING')
    } else {
        if ($pb.Attributes.Count -ne 0) { $V.Add('PARAM_ATTRIBUTE') }
        if ($pb.Parameters.Count -ne 3) {
            $V.Add('PARAM_COUNT')
        } else {
            for ($i = 0; $i -lt 3; $i++) {
                $p = $pb.Parameters[$i]
                if ($p.Name.VariablePath.UserPath -cne $expected[$i][0]) { $V.Add('PARAM_NAME') }
                if ($null -ne $p.DefaultValue) { $V.Add('PARAM_DEFAULT') }
                $types = @($p.Attributes | Where-Object { $_ -is [TypeConstraintAst] })
                $attrs = @($p.Attributes | Where-Object { -not ($_ -is [TypeConstraintAst]) })
                if ($types.Count -ne 1 -or $types[0].TypeName.FullName -ne $expected[$i][1]) {
                    $V.Add('PARAM_TYPE')
                }
                if ($attrs.Count -ne 1 -or -not (Test-MandatoryAttribute $attrs[0])) {
                    $V.Add('PARAM_ATTRIBUTE')
                }
            }
        }
    }
    $st = $Ast.EndBlock.Statements
    if ($st.Count -eq 0) { $V.Add('FINAL_CALL'); return }
    for ($i = 0; $i -lt $st.Count - 1; $i++) {
        if (-not ($st[$i] -is [FunctionDefinitionAst])) { $V.Add('TOP_STATEMENT') }
    }
    $last = $st[$st.Count - 1]
    $finalOk = $false
    if ($last -is [PipelineAst] -and $last.PipelineElements.Count -eq 1 -and
        $last.PipelineElements[0] -is [CommandAst]) {
        $cmd = $last.PipelineElements[0]
        $el = $cmd.CommandElements
        if ($cmd.InvocationOperator -eq [TokenKind]::Unknown -and $el.Count -eq 7 -and
            $cmd.GetCommandName() -eq $EntryName) {
            $finalOk = $true
            for ($i = 0; $i -lt 3; $i++) {
                $pp = $el[1 + 2 * $i]
                $vv = $el[2 + 2 * $i]
                if (-not ($pp -is [CommandParameterAst]) -or $pp.ParameterName -cne $expected[$i][0] -or
                    $null -ne $pp.Argument -or -not ($vv -is [VariableExpressionAst]) -or
                    $vv.VariablePath.UserPath -cne $expected[$i][0]) {
                    $finalOk = $false
                }
            }
        }
    }
    if (-not $finalOk) { $V.Add('FINAL_CALL') }
    $seen = @{}
    $allowed = @($EntryName) + $LogicNames
    foreach ($f in (Get-FunctionDefs $Ast)) {
        $key = $f.Name.ToLowerInvariant()
        if ($seen.ContainsKey($key)) { $V.Add('FUNC_DUPLICATE') }
        $seen[$key] = $true
        if (-not ($allowed -contains $f.Name)) { $V.Add('FUNC_UNKNOWN') }
        if ($f.IsFilter -or $f.IsWorkflow) { $V.Add('FUNC_KIND') }
        if ($null -ne $f.Parameters -and $f.Parameters.Count -gt 0) { $V.Add('FUNC_PARAM_STYLE') }
        $b = $f.Body
        if ($null -ne $b.BeginBlock -or $null -ne $b.ProcessBlock -or $null -ne $b.DynamicParamBlock) {
            $V.Add('FUNC_BLOCKS')
        }
        if ($null -ne $b.EndBlock -and -not $b.EndBlock.Unnamed) { $V.Add('FUNC_BLOCKS') }
        if ($null -ne $b.ParamBlock) {
            if ($b.ParamBlock.Attributes.Count -gt 0) { $V.Add('FUNC_PARAM_ATTRIBUTE') }
            foreach ($p in $b.ParamBlock.Parameters) {
                if ($null -ne $p.DefaultValue) { $V.Add('FUNC_DEFAULT') }
                if ($p.Attributes.Count -ne 1 -or -not ($p.Attributes[0] -is [TypeConstraintAst])) {
                    $V.Add('FUNC_PARAM_ATTRIBUTE')
                }
            }
        }
    }
    foreach ($n in $allowed) {
        if (-not $seen.ContainsKey($n.ToLowerInvariant())) { $V.Add('FUNC_MISSING') }
    }
}

function Add-StatementViolations($Statements, [string]$Fn, $V) {
    foreach ($s in $Statements) {
        if ($s -is [AssignmentStatementAst]) {
            $l = $s.Left
            if (-not ($l -is [VariableExpressionAst] -or $l -is [MemberExpressionAst] -or $l -is [IndexExpressionAst])) {
                $V.Add('ASSIGN_TARGET')
            }
            if ($null -eq (Get-SingleElement $s.Right)) { $V.Add('PIPELINE') }
        } elseif ($s -is [PipelineAst] -or $s -is [CommandExpressionAst]) {
            $ok = $false
            $el = Get-SingleElement $s
            if ($el -is [CommandExpressionAst]) {
                $e = $el.Expression
                if ($e -is [ConvertExpressionAst] -and $e.Type.TypeName.FullName -eq 'void') { $ok = $true }
            }
            if (-not $ok) { $V.Add('UNASSIGNED') }
        } elseif ($s -is [IfStatementAst]) {
            foreach ($cl in $s.Clauses) {
                if ($null -eq (Get-SingleElement $cl.Item1)) { $V.Add('PIPELINE') }
                Add-StatementViolations $cl.Item2.Statements $Fn $V
            }
            if ($null -ne $s.ElseClause) { Add-StatementViolations $s.ElseClause.Statements $Fn $V }
        } elseif ($s -is [WhileStatementAst] -or $s -is [ForStatementAst] -or $s -is [ForEachStatementAst]) {
            Add-StatementViolations $s.Body.Statements $Fn $V
        } elseif ($s -is [BreakStatementAst] -or $s -is [ContinueStatementAst]) {
            if ($null -ne $s.Label) { $V.Add('LABEL') }
        } elseif ($s -is [ReturnStatementAst]) {
            $ok = $false
            $el = Get-SingleElement $s.Pipeline
            if ($el -is [CommandExpressionAst]) {
                $e = $el.Expression
                if (($e -is [VariableExpressionAst] -and -not $e.Splatted) -or $e -is [StringConstantExpressionAst]) {
                    $ok = $true
                }
            }
            if (-not $ok) { $V.Add('RETURN_FORM') }
        } elseif ($s -is [TryStatementAst]) {
            if ($Fn -ne 'Invoke-W1XPort') { $V.Add('TRY_OUTSIDE_PORT') }
            if ($null -ne $s.Finally) { $V.Add('TRY_FORM') }
            Add-StatementViolations $s.Body.Statements $Fn $V
            foreach ($cc in $s.CatchClauses) { Add-StatementViolations $cc.Body.Statements $Fn $V }
        } elseif ($s -is [ThrowStatementAst]) {
            $V.Add('THROW')
        } else {
            $V.Add('STATEMENT_FORM')
        }
    }
}

function Add-ExpressionViolations($Function, $V) {
    $fn = $Function.Name
    $aliases = Get-RefAliases $Function
    $nodes = $Function.Body.FindAll({ param($n) $true }, $true)
    foreach ($n in $nodes) {
        if ($n -is [CommandAst]) {
            $name = $n.GetCommandName()
            if ($n.InvocationOperator -eq [TokenKind]::Dot) {
                $V.Add('DOT_SOURCE')
            } elseif ($n.InvocationOperator -eq [TokenKind]::Ampersand) {
                if ($fn -ne 'Invoke-W1XPort') { $V.Add('AMPERSAND') }
            } elseif ($null -eq $name) {
                $V.Add('DYNAMIC_COMMAND')
            } elseif ($LogicNames -contains $name) {
                $null = $name
            } elseif ($name -eq 'ConvertTo-Json' -and $fn -eq 'ConvertTo-W1XRecordLine' -and
                @($n.CommandElements | Where-Object { $_ -is [CommandParameterAst] -and $_.ParameterName -eq 'Compress' }).Count -eq 1) {
                $null = $name
            } else {
                $V.Add('COMMAND')
            }
        } elseif ($n -is [InvokeMemberExpressionAst]) {
            $m = Get-MemberName $n
            $t = $n.Expression
            $argc = 0
            if ($null -ne $n.Arguments) { $argc = $n.Arguments.Count }
            $ok = $false
            if ($n.Static -and $t -is [TypeExpressionAst] -and $t.TypeName.FullName -eq 'byte[]' -and
                $m -eq 'new' -and $argc -eq 1 -and $n.Arguments[0] -is [ConstantExpressionAst]) {
                $ok = $true
            } elseif (-not $n.Static -and @('GetBytes', 'GetString') -contains $m -and $argc -eq 1 -and
                $t -is [MemberExpressionAst] -and $t.Static -and $t.Expression -is [TypeExpressionAst] -and
                $t.Expression.TypeName.FullName -eq 'System.Text.Encoding' -and (Get-MemberName $t) -eq 'ASCII') {
                $ok = $true
            } elseif ($m -ceq 'ToString' -and $argc -eq 1 -and $n.Arguments[0] -is [StringConstantExpressionAst] -and
                $n.Arguments[0].Value -ceq 'x' -and $t -is [MemberExpressionAst] -and (Test-IsCVar $t.Expression) -and
                (Get-MemberName $t) -eq 'CValue') {
                $ok = $true
            } elseif ($m -eq 'GetType' -and $argc -eq 0 -and -not (Test-RefSlot $t $aliases)) {
                $ok = $true
            } elseif ($m -eq 'ContainsKey' -and $argc -eq 1 -and $n.Arguments[0] -is [StringConstantExpressionAst] -and
                -not (Test-RefSlot $t $aliases)) {
                $ok = $true
            }
            if (-not $ok) { $V.Add('METHOD') }
        } elseif ($n -is [MemberExpressionAst]) {
            $m = Get-MemberName $n
            if (@('PSObject', 'PSBase', 'PSTypeNames', 'PSAdapted', 'PSExtended') -contains $m) { $V.Add('REFLECTION') }
            if ($n.Member -isnot [StringConstantExpressionAst]) { $V.Add('DYNAMIC_MEMBER') }
            if ($n.Static -and -not ($n.Expression -is [TypeExpressionAst] -and
                $n.Expression.TypeName.FullName -eq 'System.Text.Encoding' -and $m -eq 'ASCII')) {
                $V.Add('STATIC_MEMBER')
            }
        }
        if ($n -is [BinaryExpressionAst]) {
            $op = $n.Operator.ToString()
            if ($op -eq 'As') { $V.Add('AS_OPERATOR') }
            if ($op -eq 'Is' -or $op -eq 'IsNot') { $V.Add('IS_OPERATOR') }
            if ($op -eq 'Format') { $V.Add('FORMAT_OPERATOR') }
        }
        if ($n -is [ConvertExpressionAst]) {
            if (@('void', 'ordered') -notcontains $n.Type.TypeName.FullName) { $V.Add('CAST') }
        }
        if ($n -is [TypeExpressionAst]) {
            if ($AllowedTypes -notcontains $n.TypeName.FullName) { $V.Add('TYPE') }
        }
        if ($n -is [ExpandableStringExpressionAst]) { $V.Add('INTERPOLATION') }
        if ($n -is [ScriptBlockExpressionAst]) { $V.Add('SCRIPTBLOCK') }
        if ($n -is [UsingExpressionAst]) { $V.Add('SCOPE_VAR') }
        if ($n -is [VariableExpressionAst]) {
            $vp = $n.VariablePath
            if ($vp.IsGlobal -or $vp.IsScript -or $vp.IsPrivate -or $vp.DriveName -eq 'env' -or
                @('host', 'ExecutionContext', 'PSCmdlet') -contains $vp.UserPath) {
                $V.Add('SCOPE_VAR')
            }
        }
        if ((Test-RefSlot $n $aliases) -and -not (Test-RefContext $n)) { $V.Add('REF_USE') }
    }
}

function Add-GlobalViolations($Ast, $V) {
    $entry = $null
    foreach ($f in (Get-FunctionDefs $Ast)) {
        if ($f.Name -eq $EntryName) { $entry = $f }
    }
    foreach ($n in $Ast.FindAll({ param($x) $true }, $true)) {
        if ($n -is [CommandAst] -and $n.InvocationOperator -eq [TokenKind]::Dot) { $V.Add('DOT_SOURCE') }
        $inEntry = ($null -ne $entry -and $n.Extent.StartOffset -ge $entry.Extent.StartOffset -and
            $n.Extent.EndOffset -le $entry.Extent.EndOffset)
        if ($inEntry) { continue }
        $native = $false
        if ($n -is [CommandAst] -and $n.GetCommandName() -eq 'Add-Type') { $native = $true }
        if ($n -is [StringConstantExpressionAst] -and $n.Value -match 'DllImport') { $native = $true }
        if (($n -is [TypeExpressionAst] -or $n -is [TypeConstraintAst]) -and
            $n.TypeName.FullName -match 'Process|Console|DllImport|Marshal') {
            $native = $true
        }
        if ($native) { $V.Add('NATIVE_OUTSIDE_ENTRY') }
    }
}

function Get-W1XViolations([string]$Text) {
    $v = New-Object System.Collections.Generic.List[string]
    $tk = $null
    $pe = $null
    $ast = [Parser]::ParseInput($Text, [ref]$tk, [ref]$pe)
    if ($pe.Count -gt 0) { $v.Add('PARSE'); return ,$v }
    Add-TopLevelViolations $ast $v
    foreach ($f in (Get-FunctionDefs $ast)) {
        if ($LogicNames -contains $f.Name) {
            if ($null -ne $f.Body.EndBlock) {
                if ($null -ne $f.Body.EndBlock.Traps -and $f.Body.EndBlock.Traps.Count -gt 0) { $v.Add('TRAP') }
                Add-StatementViolations $f.Body.EndBlock.Statements $f.Name $v
            }
            Add-ExpressionViolations $f $v
        }
    }
    Add-GlobalViolations $ast $v
    return ,$v
}

# ---------------------------------------------------------------- entry destinations (D4 9.1)
# Narrow CANONICAL entry form fixed here for root review (HT-R1 item 5). It is NOT a universal
# analysis of the entry and does not judge port bodies; it only accepts this exact sequence:
#   Set-StrictMode -Version Latest; $ErrorActionPreference = 'Stop'; $C = New-W1XCustody;
#   $Ports = @{ <exactly the 31 port names> = { <script block, never executed here> } };
#   $o = 'RETAIN'; try { $o = Invoke-W1XHostLogic $Ports $C $BaseExecutable $PSScriptRoot }
#   catch { <the three D4 statements, compared whitespace-collapsed> } (no finally);
#   if ($o -ceq 'EMITTED') { exit 0 }; if ($o -ceq 'EMIT_RAISED') { exit 3 };
#   while ($true) { try { $null = & $Ports['Sleep'] <C0 retention slice> } catch { } }
# and nothing else: exactly two exits (those two branches) and no return/break/continue/throw/
# trap outside port script blocks. Destinations are proved by these positions, never by the mere
# presence of literals. Parse only; the entry is never evaluated.

$EntryCatchCanon = @(
    'if ($null -eq $C.FirstFault) { $C.FirstFault = $_.Exception }',
    "if (`$C.FirstError -ceq 'NONE') { `$C.FirstError = 'INTERNAL' }",
    "`$o = 'RETAIN'"
)

function Get-At($List, [int]$Index) {
    if ($Index -lt $List.Count) { return $List[$Index] }
    return $null
}

function Test-EntryVar($Node, [string]$Name) {
    return ($Node -is [VariableExpressionAst] -and -not $Node.Splatted -and $Node.VariablePath.UserPath -ceq $Name)
}

function Test-EntryAssign($S, [string]$Name) {
    return ($S -is [AssignmentStatementAst] -and $S.Operator -eq [TokenKind]::Equals -and (Test-EntryVar $S.Left $Name))
}

function Test-EntryStringAssign($S, [string]$Name, [string]$Value) {
    if (-not (Test-EntryAssign $S $Name)) { return $false }
    $e = Get-AssignedExpression $S
    return ($e -is [StringConstantExpressionAst] -and $e.Value -ceq $Value)
}

function Test-EntryCommand($El, [string]$Name, [int]$Count) {
    return ($El -is [CommandAst] -and $El.InvocationOperator -eq [TokenKind]::Unknown -and
        $El.GetCommandName() -ceq $Name -and $El.CommandElements.Count -eq $Count)
}

function Test-EntryStrict($S) {
    $el = Get-SingleElement $S
    if (-not (Test-EntryCommand $el 'Set-StrictMode' 3)) { return $false }
    $p = $el.CommandElements[1]
    $a = $el.CommandElements[2]
    return ($p -is [CommandParameterAst] -and $p.ParameterName -ceq 'Version' -and $null -eq $p.Argument -and
        $a -is [StringConstantExpressionAst] -and $a.Value -ceq 'Latest')
}

function Test-EntryCustody($S) {
    if (-not (Test-EntryAssign $S 'C')) { return $false }
    return (Test-EntryCommand (Get-SingleElement $S.Right) 'New-W1XCustody' 1)
}

function Test-EntryPorts($S) {
    # Ports are DEFINED as script blocks under exactly the port names; nothing is invoked here.
    if (-not (Test-EntryAssign $S 'Ports')) { return $false }
    $h = Get-AssignedExpression $S
    if (-not ($h -is [HashtableAst]) -or $h.KeyValuePairs.Count -ne $AllPorts.Count) { return $false }
    $keys = New-Object System.Collections.Generic.List[string]
    foreach ($kv in $h.KeyValuePairs) {
        if (-not ($kv.Item1 -is [StringConstantExpressionAst])) { return $false }
        $keys.Add($kv.Item1.Value)
        $val = Get-SingleElement $kv.Item2
        if (-not ($val -is [CommandExpressionAst] -and $val.Expression -is [ScriptBlockExpressionAst])) { return $false }
    }
    foreach ($n in $AllPorts) {
        if (-not $keys.Contains($n)) { return $false }
    }
    return $true
}

function Test-EntryLogicCall($TryAst) {
    $b = $TryAst.Body.Statements
    if ($b.Count -ne 1 -or -not (Test-EntryAssign $b[0] 'o')) { return $false }
    $el = Get-SingleElement $b[0].Right
    if (-not (Test-EntryCommand $el 'Invoke-W1XHostLogic' 5)) { return $false }
    $want = @('Ports', 'C', 'BaseExecutable', 'PSScriptRoot')
    for ($i = 0; $i -lt 4; $i++) {
        if (-not (Test-EntryVar $el.CommandElements[1 + $i] $want[$i])) { return $false }
    }
    return $true
}

function Test-EntryCatch($TryAst) {
    if ($TryAst.CatchClauses.Count -ne 1) { return $false }
    $cs = $TryAst.CatchClauses[0].Body.Statements
    if ($cs.Count -ne $EntryCatchCanon.Count) { return $false }
    for ($i = 0; $i -lt $cs.Count; $i++) {
        if (($cs[$i].Extent.Text -replace '\s+', ' ').Trim() -cne $EntryCatchCanon[$i]) { return $false }
    }
    return $true
}

function Test-EntryExitBranch($S, [string]$Outcome, [int]$Code) {
    if (-not ($S -is [IfStatementAst]) -or $S.Clauses.Count -ne 1 -or $null -ne $S.ElseClause) { return $false }
    $cond = Get-SingleElement $S.Clauses[0].Item1
    if (-not ($cond -is [CommandExpressionAst])) { return $false }
    $b = $cond.Expression
    if (-not ($b -is [BinaryExpressionAst]) -or $b.Operator -ne [TokenKind]::Ceq -or
        -not (Test-EntryVar $b.Left 'o') -or -not ($b.Right -is [StringConstantExpressionAst]) -or
        $b.Right.Value -cne $Outcome) {
        return $false
    }
    $body = $S.Clauses[0].Item2.Statements
    if ($body.Count -ne 1 -or -not ($body[0] -is [ExitStatementAst])) { return $false }
    $x = Get-SingleElement $body[0].Pipeline
    return ($x -is [CommandExpressionAst] -and $x.Expression -is [ConstantExpressionAst] -and
        $x.Expression.Value -is [int] -and $x.Expression.Value -eq $Code)
}

function Add-EntryRetentionViolations($S, [int]$Slice, $V) {
    $ok = $false
    if ($S -is [WhileStatementAst] -and $null -eq $S.Label) {
        $cond = Get-SingleElement $S.Condition
        $body = $S.Body.Statements
        if ($cond -is [CommandExpressionAst] -and (Test-EntryVar $cond.Expression 'true') -and
            $body.Count -eq 1 -and $body[0] -is [TryStatementAst]) {
            $t = $body[0]
            if ($null -eq $t.Finally -and $t.CatchClauses.Count -eq 1 -and $t.CatchClauses[0].IsCatchAll -and
                $t.CatchClauses[0].Body.Statements.Count -eq 0 -and $t.Body.Statements.Count -eq 1 -and
                (Test-EntryAssign $t.Body.Statements[0] 'null')) {
                $call = Get-SingleElement $t.Body.Statements[0].Right
                if ($call -is [CommandAst] -and $call.InvocationOperator -eq [TokenKind]::Ampersand -and
                    $call.CommandElements.Count -eq 2) {
                    $target = $call.CommandElements[0]
                    if ($target -is [IndexExpressionAst] -and (Test-EntryVar $target.Target 'Ports') -and
                        $target.Index -is [StringConstantExpressionAst] -and $target.Index.Value -ceq 'Sleep') {
                        $ok = $true
                        $arg = $call.CommandElements[1]
                        if (-not ($arg -is [ConstantExpressionAst] -and $arg.Value -is [int] -and $arg.Value -eq $Slice)) {
                            $V.Add('RETENTION_SLICE')
                        }
                    }
                }
            }
        }
    }
    if (-not $ok) { $V.Add('RETENTION_LOOP') }
}

function Test-EntryInPortBody($Node, $Body) {
    $p = $Node.Parent
    while ($null -ne $p -and -not [object]::ReferenceEquals($p, $Body)) {
        if ($p -is [ScriptBlockExpressionAst]) { return $true }
        $p = $p.Parent
    }
    return $false
}

function Get-W1XEntryViolations([string]$Text, [int]$RetentionSlice) {
    $v = New-Object System.Collections.Generic.List[string]
    $tk = $null
    $pe = $null
    $ast = [Parser]::ParseInput($Text, [ref]$tk, [ref]$pe)
    if ($pe.Count -gt 0) { $v.Add('PARSE'); return ,$v }
    $defs = @((Get-FunctionDefs $ast) | Where-Object { $_.Name -eq $EntryName })
    if ($defs.Count -ne 1 -or $null -eq $defs[0].Body.EndBlock) { $v.Add('ENTRY_MISSING'); return ,$v }
    $e = $defs[0]
    $st = @($e.Body.EndBlock.Statements)
    $ti = -1
    $tries = 0
    for ($i = 0; $i -lt $st.Count; $i++) {
        if ($st[$i] -is [TryStatementAst]) { $tries++; $ti = $i }
    }
    if ($tries -ne 1) { $v.Add('ENTRY_TRY'); return ,$v }
    $pre = @()
    if ($ti -gt 0) { $pre = @($st[0..($ti - 1)]) }
    $tail = @()
    if ($ti + 1 -lt $st.Count) { $tail = @($st[($ti + 1)..($st.Count - 1)]) }
    if ($pre.Count -ne 5) { $v.Add('ENTRY_PREFIX') }
    if (-not (Test-EntryStrict (Get-At $pre 0))) { $v.Add('ENTRY_STRICT') }
    if (-not (Test-EntryStringAssign (Get-At $pre 1) 'ErrorActionPreference' 'Stop')) { $v.Add('ENTRY_EAP') }
    if (-not (Test-EntryCustody (Get-At $pre 2))) { $v.Add('ENTRY_CUSTODY') }
    if (-not (Test-EntryPorts (Get-At $pre 3))) { $v.Add('ENTRY_PORTS') }
    if (-not (Test-EntryStringAssign (Get-At $pre 4) 'o' 'RETAIN')) { $v.Add('ENTRY_DEFAULT_RETAIN') }
    $t = $st[$ti]
    if ($t.CatchClauses.Count -ne 1 -or -not $t.CatchClauses[0].IsCatchAll -or $null -ne $t.Finally) {
        $v.Add('ENTRY_TRY')
    }
    if (-not (Test-EntryLogicCall $t)) { $v.Add('ENTRY_LOGIC_CALL') }
    if (-not (Test-EntryCatch $t)) { $v.Add('ENTRY_CATCH') }
    if ($tail.Count -ne 3) { $v.Add('ENTRY_TAIL') }
    if (-not (Test-EntryExitBranch (Get-At $tail 0) 'EMITTED' 0)) { $v.Add('EXIT_EMITTED') }
    if (-not (Test-EntryExitBranch (Get-At $tail 1) 'EMIT_RAISED' 3)) { $v.Add('EXIT_EMIT_RAISED') }
    Add-EntryRetentionViolations (Get-At $tail 2) $RetentionSlice $v
    # Exits anywhere (port bodies included) would leave H: exactly the two branch exits exist.
    $exits = @($e.Body.FindAll({ param($x) $x -is [ExitStatementAst] }, $true))
    if ($exits.Count -ne 2) { $v.Add('ENTRY_ESCAPE') }
    $flow = @($e.Body.FindAll({ param($x) $x -is [ReturnStatementAst] -or $x -is [BreakStatementAst] -or
                $x -is [ContinueStatementAst] -or $x -is [ThrowStatementAst] -or $x -is [TrapStatementAst] }, $true))
    foreach ($x in $flow) {
        if (-not (Test-EntryInPortBody $x $e.Body)) { $v.Add('ENTRY_ESCAPE') }
    }
    return ,$v
}

# ---------------------------------------------------------------- inert checker fixtures (TEXT)

$GoodFixture = @'
param(
    [Parameter(Mandatory = $true)][string]$BaseExecutable,
    [Parameter(Mandatory = $true)][string]$BaseSha256,
    [Parameter(Mandatory = $true)][long]$BaseSizeBytes
)

function Invoke-W1XHostEntry {
    param([string]$BaseExecutable, [string]$BaseSha256, [long]$BaseSizeBytes)
    $unused = 1
}

function New-W1XCustody {
    $c = @{ FState = 'NONE'; F = $null }
    return $c
}

function Invoke-W1XPort {
    param([hashtable]$Ports, [hashtable]$C, [string]$Name, [object[]]$Arguments)
    $raw = $null
    try {
        $raw = & $Ports[$Name] @Arguments
    } catch {
        $raw = $null
    }
    if ($null -ne $raw -and $raw.GetType() -eq [hashtable] -and $raw.Count -eq 4 -and $raw.ContainsKey('Ref')) {
        if ($raw.Status -eq 'CONTROL' -and $null -ne $raw.Ref -and $null -eq $C.FirstControl) {
            $C.FirstControl = $raw.Ref
        }
    }
    return $raw
}

function Invoke-W1XHostLogic {
    param([hashtable]$Ports, [hashtable]$C, [string]$Application, [string]$Directory)
    $r = Invoke-W1XPort $Ports $C 'CreateJob' @()
    if ($null -ne $r -and $r.GetType() -eq [hashtable] -and $r.ContainsKey('Status')) {
        $C.F = $r.Ref
    }
    if ($null -eq $C.F) {
        return 'RETAIN'
    }
    $f = $C.F
    $null = Invoke-W1XPort $Ports $C 'CloseRef' @($f)
    $hex = $C.CValue.ToString('x')
    $text = 'W1XT1 ' + $hex
    $buf = [byte[]]::new(23)
    $bytes = [System.Text.Encoding]::ASCII.GetBytes($text)
    $i = 0
    while ($i -lt $bytes.Length) {
        $buf[$i] = $bytes[$i]
        $i = $i + 1
    }
    $null = Invoke-W1XPort $Ports $C 'WriteIn' @($C.In, $buf, $i)
    [void](Test-W1XReleasable $r)
    $joined = @('a', 'b') -join ' '
    foreach ($k in @('BASE', 'NS')) {
        if ($null -eq $C.Asset[$k]) {
            continue
        }
        break
    }
    $o = 'EMITTED'
    return $o
}

function Invoke-W1XPreStartRelease {
    param([hashtable]$Ports, [hashtable]$C)
    $o = 'RETAIN'
    return $o
}

function Invoke-W1XPostExit {
    param([hashtable]$Ports, [hashtable]$C)
    for ($i = 0; $i -lt 2; $i = $i + 1) {
        $x = $i
    }
    return 'RELEASED'
}

function Read-W1XAck {
    param([hashtable]$Ports, [hashtable]$C)
    $a = @{ Ack = 'MISSING'; Category = $null; Extra = 0; Fault = $false }
    return $a
}

function Read-W1XTuple {
    param([hashtable]$Ports, [hashtable]$C, [string]$Which)
    $t = @{ Valid = $false; Total = $null; Active = $null; Members = $null }
    return $t
}

function Test-W1XReleasable {
    param([hashtable]$Tuple)
    $ok = $Tuple.Valid -eq $true
    return $ok
}

function Test-W1XLocalPath {
    param([string]$Value)
    $ok = $Value -cmatch '^(?:[A-Za-z]:)$' -and $Value.Length -le 1024
    return $ok
}

function Format-W1XArguments {
    param([string]$SMain, [string]$Application, [string]$Directory)
    $s = '-I -B -S "' + $SMain + '"'
    return $s
}

function New-W1XRecord {
    param([hashtable]$C)
    $rec = [ordered]@{ kind = 'W1XJ1' }
    return $rec
}

function Test-W1XRecordCoherence {
    param([System.Collections.Specialized.OrderedDictionary]$Record)
    $ok = $Record.Count -eq 21
    return $ok
}

function ConvertTo-W1XRecordLine {
    param([System.Collections.Specialized.OrderedDictionary]$Record)
    $line = ConvertTo-Json -InputObject $Record -Compress
    return $line
}

Invoke-W1XHostEntry -BaseExecutable $BaseExecutable -BaseSha256 $BaseSha256 -BaseSizeBytes $BaseSizeBytes
'@

$GoodFixture = $GoodFixture -replace "`r`n", "`n"

function New-BadFixture([string]$From, [string]$To) {
    # A missing/ambiguous anchor yields $null; the owning sanity case then fails explicitly.
    $count = ([regex]::Matches($GoodFixture, [regex]::Escape($From))).Count
    if ($count -ne 1) { return $null }
    return $GoodFixture.Replace($From, $To)
}

$LogicAnchor = "    `$o = 'EMITTED'`n"
$BadFixtures = [ordered]@{
    'top_extra_statement'       = @('TOP_STATEMENT', (New-BadFixture "`nfunction Invoke-W1XHostEntry" "`n`$z = 1`n`nfunction Invoke-W1XHostEntry"))
    'top_requires'              = @('REQUIRES', ("#requires -Version 5.1`n" + $GoodFixture))
    'top_cmdletbinding'         = @('PARAM_ATTRIBUTE', (New-BadFixture "param(`n    [Parameter(Mandatory = `$true)][string]`$BaseExecutable" "[CmdletBinding()]`nparam(`n    [Parameter(Mandatory = `$true)][string]`$BaseExecutable"))
    'top_default'               = @('PARAM_DEFAULT', (New-BadFixture "[string]`$BaseSha256,`n" "[string]`$BaseSha256 = 'x',`n"))
    'top_final_call'            = @('FINAL_CALL', (New-BadFixture " -BaseSizeBytes `$BaseSizeBytes" ''))
    'func_duplicate_case'       = @('FUNC_DUPLICATE', (New-BadFixture "function Invoke-W1XPreStartRelease {" "function new-w1xcustody {`n    `$c = 1`n    return `$c`n}`n`nfunction Invoke-W1XPreStartRelease {"))
    'func_unknown'              = @('FUNC_UNKNOWN', (New-BadFixture "function Invoke-W1XPreStartRelease {" "function Get-W1XExtra {`n    `$c = 1`n    return `$c`n}`n`nfunction Invoke-W1XPreStartRelease {"))
    'func_default'              = @('FUNC_DEFAULT', (New-BadFixture "param([string]`$Value)" "param([string]`$Value = 'C:\x')"))
    'func_filter'               = @('FUNC_KIND', (New-BadFixture "function Test-W1XReleasable {" "filter Test-W1XReleasable {"))
    'func_begin_block'          = @('FUNC_BLOCKS', (New-BadFixture "    param([hashtable]`$Tuple)`n    `$ok = `$Tuple.Valid -eq `$true`n    return `$ok" "    param([hashtable]`$Tuple)`n    begin { `$b = 1 }`n    end {`n        `$ok = `$Tuple.Valid -eq `$true`n        return `$ok`n    }"))
    'dot_source'                = @('DOT_SOURCE', (New-BadFixture $LogicAnchor ("    . 'C:\w1fake\c0.ps1'`n" + $LogicAnchor)))
    'add_type_in_logic'         = @('NATIVE_OUTSIDE_ENTRY', (New-BadFixture $LogicAnchor ("    `$t = Add-Type -TypeDefinition 'x'`n" + $LogicAnchor)))
    'dllimport_in_logic'        = @('NATIVE_OUTSIDE_ENTRY', (New-BadFixture $LogicAnchor ("    `$t = 'DllImport'`n" + $LogicAnchor)))
    'write_output'              = @('COMMAND', (New-BadFixture $LogicAnchor ("    Write-Output 'x'`n" + $LogicAnchor)))
    'unassigned_call'           = @('UNASSIGNED', (New-BadFixture $LogicAnchor ("    Test-W1XReleasable `$r`n" + $LogicAnchor)))
    'unassigned_value'          = @('UNASSIGNED', (New-BadFixture $LogicAnchor ("    `$hex`n" + $LogicAnchor)))
    'global_var'                = @('SCOPE_VAR', (New-BadFixture $LogicAnchor ("    `$global:leak = 1`n" + $LogicAnchor)))
    'env_var'                   = @('SCOPE_VAR', (New-BadFixture $LogicAnchor ("    `$t = `$env:PATH`n" + $LogicAnchor)))
    'throw_in_logic'            = @('THROW', (New-BadFixture $LogicAnchor ("    throw 'x'`n" + $LogicAnchor)))
    'try_in_logic'              = @('TRY_OUTSIDE_PORT', (New-BadFixture $LogicAnchor ("    try {`n        `$t = 1`n    } catch {`n        `$t = 2`n    }`n" + $LogicAnchor)))
    'array_return'              = @('RETURN_FORM', (New-BadFixture "    `$o = 'EMITTED'`n    return `$o" "    `$o = 'EMITTED'`n    return @(`$o, `$o)"))
    'hidden_call_condition'     = @('COMMAND', (New-BadFixture "    if (`$null -eq `$C.F) {" "    if ((Get-Item 'C:\w1fake') -and `$null -eq `$C.F) {"))
    'hidden_static_rhs'         = @('METHOD', (New-BadFixture $LogicAnchor ("    `$t = [System.IO.File]::ReadAllBytes('C:\w1fake')`n" + $LogicAnchor)))
    'hidden_method_rhs'         = @('METHOD', (New-BadFixture $LogicAnchor ("    `$t = `$text.Substring(1)`n" + $LogicAnchor)))
    'ampersand_in_logic'        = @('AMPERSAND', (New-BadFixture $LogicAnchor ("    `$t = & `$Ports['CreateJob']`n" + $LogicAnchor)))
    'invoke_method'             = @('METHOD', (New-BadFixture $LogicAnchor ("    `$t = `$Ports['CreateJob'].Invoke()`n" + $LogicAnchor)))
    'reflection_psobject'       = @('REFLECTION', (New-BadFixture $LogicAnchor ("    `$t = `$r.PSObject`n" + $LogicAnchor)))
    'as_operator'               = @('AS_OPERATOR', (New-BadFixture $LogicAnchor ("    `$t = `$r -as [hashtable]`n" + $LogicAnchor)))
    'is_operator_alone'         = @('IS_OPERATOR', (New-BadFixture $LogicAnchor ("    `$t = `$r -is [hashtable]`n" + $LogicAnchor)))
    'gettype_on_ref'            = @('REF_USE', (New-BadFixture $LogicAnchor ("    `$t = `$C.F.GetType()`n" + $LogicAnchor)))
    'count_on_ref'              = @('REF_USE', (New-BadFixture $LogicAnchor ("    `$t = `$r.Ref.Count`n" + $LogicAnchor)))
    'length_on_ref_alias'       = @('REF_USE', (New-BadFixture $LogicAnchor ("    `$t = `$f.Length`n" + $LogicAnchor)))
    'member_on_ref'             = @('REF_USE', (New-BadFixture $LogicAnchor ("    `$t = `$C.PS.Id`n" + $LogicAnchor)))
    'cast_ref'                  = @('REF_USE', (New-BadFixture $LogicAnchor ("    `$t = [string]`$C.F`n" + $LogicAnchor)))
    'interpolate_ref'           = @('REF_USE', (New-BadFixture $LogicAnchor ("    `$t = `"x`$(`$C.F)`"`n" + $LogicAnchor)))
    'concat_ref'                = @('REF_USE', (New-BadFixture $LogicAnchor ("    `$t = 'a' + `$C.F`n" + $LogicAnchor)))
    'join_ref'                  = @('REF_USE', (New-BadFixture $LogicAnchor ("    `$t = @(`$C.F) -join ','`n" + $LogicAnchor)))
    'asset_ref_member'          = @('REF_USE', (New-BadFixture $LogicAnchor ("    `$t = `$C.Asset['BASE'].Length`n" + $LogicAnchor)))
    'convert_tostring'          = @('METHOD', (New-BadFixture "    `$hex = `$C.CValue.ToString('x')" "    `$hex = [System.Convert]::ToString(`$C.CValue, 16)"))
    'format_operator'           = @('FORMAT_OPERATOR', (New-BadFixture "    `$hex = `$C.CValue.ToString('x')" "    `$hex = '{0:x}' -f `$C.CValue"))
    'tostring_other_format'     = @('METHOD', (New-BadFixture "    `$hex = `$C.CValue.ToString('x')" "    `$hex = `$C.CValue.ToString('X16')"))
    'console_in_logic'          = @('STATIC_MEMBER', (New-BadFixture $LogicAnchor ("    `$t = [Console]::Out`n" + $LogicAnchor)))
    'convertto_json_elsewhere'  = @('COMMAND', (New-BadFixture $LogicAnchor ("    `$t = ConvertTo-Json -InputObject `$r -Compress`n" + $LogicAnchor)))
    'pipeline_in_assignment'    = @('PIPELINE', (New-BadFixture $LogicAnchor ("    `$t = `$bytes | Test-W1XReleasable`n" + $LogicAnchor)))
}

# Canonical inert entry (TEXT only): the GOOD fixture with its stub entry body replaced. The GOOD
# fixture itself is unchanged. Port bodies are fixture-only literals; the slice below is a
# fixture value, while the source case compares against the slice read from the pinned C0.
$EntryFixtureSlice = 1000
$EntryPortsLine = '    $Ports = @{ ' + (($AllPorts | ForEach-Object { $_ + " = { 'fixture-only' }" }) -join '; ') + ' }'
$CanonicalEntryBody = @'
    Set-StrictMode -Version Latest
    $ErrorActionPreference = 'Stop'
    $C = New-W1XCustody
@PORTS@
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
        try { $null = & $Ports['Sleep'] @SLICE@ } catch { }
    }
'@
$CanonicalEntryBody = ($CanonicalEntryBody -replace "`r`n", "`n").Replace('@PORTS@', $EntryPortsLine).Replace('@SLICE@', [string]$EntryFixtureSlice) + "`n"
$EntryFixture = New-BadFixture "    `$unused = 1`n" $CanonicalEntryBody

function New-BadEntryFixture([string]$From, [string]$To) {
    # Same anchor discipline as New-BadFixture, over the canonical entry fixture.
    if ($null -eq $EntryFixture) { return $null }
    $count = ([regex]::Matches($EntryFixture, [regex]::Escape($From))).Count
    if ($count -ne 1) { return $null }
    return $EntryFixture.Replace($From, $To)
}

$SleepCall = "& `$Ports['Sleep'] $EntryFixtureSlice"
$CatchRetain = "        `$o = 'RETAIN'`n    }`n"
$BadEntryFixtures = [ordered]@{
    'emitted_exit_3'             = @('EXIT_EMITTED', (New-BadEntryFixture '{ exit 0 }' '{ exit 3 }'))
    'emitted_eq_not_ceq'         = @('EXIT_EMITTED', (New-BadEntryFixture "(`$o -ceq 'EMITTED')" "(`$o -eq 'EMITTED')"))
    'emitted_else_branch'        = @('EXIT_EMITTED', (New-BadEntryFixture '{ exit 0 }' "{ exit 0 } else { `$o = 'RETAIN' }"))
    'emit_raised_branch_missing' = @('EXIT_EMIT_RAISED', (New-BadEntryFixture "    if (`$o -ceq 'EMIT_RAISED') { exit 3 }`n" ''))
    'emit_raised_exit_0'         = @('EXIT_EMIT_RAISED', (New-BadEntryFixture '{ exit 3 }' '{ exit 0 }'))
    'emit_raised_string_exit'    = @('EXIT_EMIT_RAISED', (New-BadEntryFixture '{ exit 3 }' "{ exit '3' }"))
    'retention_slice_other'      = @('RETENTION_SLICE', (New-BadEntryFixture $SleepCall "& `$Ports['Sleep'] 500"))
    'retention_break'            = @('ENTRY_ESCAPE', (New-BadEntryFixture "$SleepCall }" "$SleepCall; break }"))
    'retention_exit'             = @('ENTRY_ESCAPE', (New-BadEntryFixture "$SleepCall }" "$SleepCall; exit 0 }"))
    'retention_close_port'       = @('RETENTION_LOOP', (New-BadEntryFixture $SleepCall "& `$Ports['CloseRef'] `$C.F"))
    'retention_catch_not_empty'  = @('RETENTION_LOOP', (New-BadEntryFixture '} catch { }' "} catch { `$o = 'X' }"))
    'retention_bounded'          = @('RETENTION_LOOP', (New-BadEntryFixture 'while ($true)' 'while ($o -ceq ''RETAIN'')'))
    'extra_after_retention'      = @('ENTRY_TAIL', (New-BadEntryFixture "} catch { }`n    }`n" "} catch { }`n    }`n    `$after = 1`n"))
    'catch_write_output'         = @('ENTRY_CATCH', (New-BadEntryFixture $CatchRetain ("        Write-Output 'x'`n" + $CatchRetain)))
    'catch_throw'                = @('ENTRY_CATCH', (New-BadEntryFixture $CatchRetain ("        throw 'x'`n" + $CatchRetain)))
    'catch_no_retain'            = @('ENTRY_CATCH', (New-BadEntryFixture $CatchRetain "    }`n"))
    'try_finally'                = @('ENTRY_TRY', (New-BadEntryFixture $CatchRetain ($CatchRetain.TrimEnd("`n") + " finally {`n        `$o = 'RETAIN'`n    }`n")))
    'default_retain_missing'     = @('ENTRY_DEFAULT_RETAIN', (New-BadEntryFixture "    `$o = 'RETAIN'`n    try {" '    try {'))
    'logic_args_swapped'         = @('ENTRY_LOGIC_CALL', (New-BadEntryFixture 'Invoke-W1XHostLogic $Ports $C' 'Invoke-W1XHostLogic $C $Ports'))
    'strictmode_missing'         = @('ENTRY_STRICT', (New-BadEntryFixture "    Set-StrictMode -Version Latest`n" ''))
    'ports_executed'             = @('ENTRY_PORTS', (New-BadEntryFixture "Sleep = { 'fixture-only' }" "Sleep = (& { 'fixture-only' })"))
    'ports_missing_key'          = @('ENTRY_PORTS', (New-BadEntryFixture "; Sleep = { 'fixture-only' }" ''))
    'port_body_exit'             = @('ENTRY_ESCAPE', (New-BadEntryFixture "Sleep = { 'fixture-only' }" 'Sleep = { exit 0 }'))
}
# Dead literals: 0, 3 and the slice all remain in the entry, but no branch routes to them.
$DeadLiteralEntryFixture = New-BadEntryFixture "    if (`$o -ceq 'EMITTED') { exit 0 }`n    if (`$o -ceq 'EMIT_RAISED') { exit 3 }`n" "    `$dead = @(0, 3, 'EMITTED', 'EMIT_RAISED')`n    exit 0`n"

# ---------------------------------------------------------------- fake world and ports

function New-FakeResult([string]$Status, $Ref = $null, $Number = $null, $Number2 = $null) {
    return @{ Status = $Status; Ref = $Ref; Number = $Number; Number2 = $Number2 }
}

function New-FakeControl {
    $obj = New-Object object
    return (New-FakeResult 'CONTROL' $obj)
}

function Get-AsciiBytes([string]$Text) {
    return ,([System.Text.Encoding]::ASCII.GetBytes($Text))
}

function New-FakeWorld {
    $w = @{
        Log = New-Object System.Collections.Generic.List[object]
        Script = @{}
        Refs = @{ F = $null; Q = $null; PS = $null; In = $null; Out = $null; Err = $null }
        Known = New-Object System.Collections.Generic.List[object]
        Custody = $null
        Assets = @{}
        Thrown = New-Object System.Collections.Generic.List[object]
        Violations = New-Object System.Collections.Generic.List[string]
        Written = New-Object System.Collections.Generic.List[object]
        Emitted = New-Object System.Collections.Generic.List[object]
        OutChunks = New-Object System.Collections.Generic.List[object]
        ErrChunks = New-Object System.Collections.Generic.List[object]
        Started = $false; Exited = $false; Killed = $false; Terminated = $false
        HangUntilKill = $false; ActiveUntilTerminate = $false
        CValue = [UInt64]12345
        ExitCodeValue = 0
        Post = @{ Total = 1; Active = 0; Members = 0 }
        Arguments = $null
    }
    $w.OutChunks.Add((Get-AsciiBytes "W1XA1 ADOPTED`n"))
    return $w
}

function Add-Script($World, [string]$Name, $Item) {
    if (-not $World.Script.ContainsKey($Name)) {
        $World.Script[$Name] = New-Object System.Collections.Generic.List[object]
    }
    $World.Script[$Name].Add($Item)
}

function Get-FakeTuple($w, $Ref) {
    if (Test-Same $Ref $w.Refs['F']) {
        return @{ Total = 0; Active = 0; Members = 0 }
    }
    if (Test-Same $Ref $w.Refs['Q']) {
        if (-not $w.Started) { return @{ Total = 0; Active = 0; Members = 0 } }
        if (-not $w.Exited) { return @{ Total = 1; Active = 1; Members = 1 } }
        if ($w.ActiveUntilTerminate -and -not $w.Terminated) { return @{ Total = 1; Active = 1; Members = 1 } }
        return $w.Post
    }
    $w.Violations.Add('QUERY_UNKNOWN_REF')
    return $null
}

function Read-FakeChunk($w, $List, [object[]]$A) {
    if ($A.Count -ne 4 -or -not (Test-ExactType $A[1] ([byte[]]))) {
        $w.Violations.Add('READ_ARGS')
        return (New-FakeResult 'INVALID')
    }
    $buf = $A[1]
    $off = [int]$A[2]
    $count = [int]$A[3]
    if ($List.Count -eq 0) { return (New-FakeResult 'OK' $null ([int]0)) }
    $item = $List[0]
    $List.RemoveAt(0)
    if ($item -is [string]) {
        switch ($item) {
            'RAISED' { return (New-FakeResult 'RAISED') }
            'INVALID' { return (New-FakeResult 'INVALID') }
            'NONUMBER' { return (New-FakeResult 'OK') }
            'LONGNUMBER' { return (New-FakeResult 'OK' $null ([long]1)) }
            'OVERCOUNT' { return (New-FakeResult 'OK' $null ([int]($count + 1))) }
            'CONTROL' { return (New-FakeControl) }
        }
        $w.Violations.Add('CHUNK')
        return (New-FakeResult 'INVALID')
    }
    $bytes = [byte[]]$item
    $n = [Math]::Min($bytes.Length, $count)
    for ($i = 0; $i -lt $n; $i++) { $buf[$off + $i] = $bytes[$i] }
    if ($bytes.Length -gt $n) {
        $rest = New-Object byte[] ($bytes.Length - $n)
        [Array]::Copy($bytes, $n, $rest, 0, $rest.Length)
        $List.Insert(0, $rest)
    }
    return (New-FakeResult 'OK' $null ([int]$n))
}

function Get-FakeDefault($w, [string]$Name, [object[]]$A) {
    switch ($Name) {
        'OpenAsset' {
            $ref = New-Object object
            $w.Assets[[string]$A[0]] = $ref
            return (New-FakeResult 'OK' $ref)
        }
        'VerifyAsset' { return (New-FakeResult 'MATCH') }
        'CloseAsset' { return (New-FakeResult 'CLOSED') }
        'BindNative' { return (New-FakeResult 'OK') }
        'CreateJob' {
            $w.Refs['F'] = New-Object object
            return (New-FakeResult 'OK' $w.Refs['F'])
        }
        'ConfigureJob' { return (New-FakeResult 'OK') }
        'QueryConfig' { return (New-FakeResult 'MATCH') }
        'QueryCounts' {
            $t = Get-FakeTuple $w $A[0]
            if ($null -eq $t) { return (New-FakeResult 'FAILED') }
            return (New-FakeResult 'OK' $null ([int]$t.Total) ([int]$t.Active))
        }
        'QueryMembers' {
            $t = Get-FakeTuple $w $A[0]
            if ($null -eq $t) { return (New-FakeResult 'FAILED') }
            return (New-FakeResult 'OK' $null ([int]$t.Members))
        }
        'DeriveQ' {
            $w.Refs['Q'] = New-Object object
            return (New-FakeResult 'OK' $w.Refs['Q'])
        }
        'DeriveC' { return (New-FakeResult 'OK' $null $w.CValue) }
        'TerminateJob' {
            $w.Terminated = $true
            return (New-FakeResult 'RETURNED')
        }
        'CloseRef' { return (New-FakeResult 'CLOSED') }
        'NewProcess' {
            $w.Refs['PS'] = New-Object object
            return (New-FakeResult 'OK' $w.Refs['PS'])
        }
        'ConfigureProcess' {
            $w.Arguments = $A[1]
            return (New-FakeResult 'OK')
        }
        'StartS' {
            $w.Started = $true
            return (New-FakeResult 'TRUE')
        }
        'Associated' { return (New-FakeResult 'TRUE') }
        'CaptureIn' { $w.Refs['In'] = New-Object object; return (New-FakeResult 'OK' $w.Refs['In']) }
        'CaptureOut' { $w.Refs['Out'] = New-Object object; return (New-FakeResult 'OK' $w.Refs['Out']) }
        'CaptureErr' { $w.Refs['Err'] = New-Object object; return (New-FakeResult 'OK' $w.Refs['Err']) }
        'KillS' {
            $w.Killed = $true
            return (New-FakeResult 'RETURNED')
        }
        'DisposeS' { return (New-FakeResult 'OK') }
        'WriteIn' {
            if ($A.Count -ne 3 -or -not (Test-ExactType $A[1] ([byte[]]))) {
                $w.Violations.Add('WRITE_ARGS')
                return (New-FakeResult 'OK')
            }
            $len = [int]$A[2]
            $copy = New-Object byte[] $len
            [Array]::Copy([byte[]]$A[1], 0, $copy, 0, $len)
            $w.Written.Add(@{ Bytes = $copy; BufferLength = ([byte[]]$A[1]).Length })
            return (New-FakeResult 'OK')
        }
        'FlushIn' { return (New-FakeResult 'OK') }
        'CloseIn' { return (New-FakeResult 'OK') }
        'EmitRecord' {
            $w.Emitted.Add($A[0])
            return (New-FakeResult 'OK')
        }
        'Sleep' { return (New-FakeResult 'OK') }
        'WaitExit' {
            if ($w.HangUntilKill -and -not $w.Killed) { return (New-FakeResult 'RUNNING') }
            $w.Exited = $true
            return (New-FakeResult 'EXITED')
        }
        'ExitCode' { return (New-FakeResult 'OK' $null ([int]$w.ExitCodeValue)) }
        'ReadOut' { return (Read-FakeChunk $w $w.OutChunks $A) }
        'ReadErr' { return (Read-FakeChunk $w $w.ErrChunks $A) }
    }
    $w.Violations.Add('UNKNOWN_PORT ' + $Name)
    return (New-FakeResult 'INVALID')
}

# Minimal fake fidelity by ROLE, IDENTITY and LIFETIME (HT-R1 item 3). These are contract
# preconditions of the ports, not an OS model: a reference is usable only after a positive
# acquisition of that role, only while no close was attempted on it, and UNKNOWN/CONTROL or
# malformed results never become known objects. Violations yield the full four-key UNKNOWN
# carrier and a recorded violation (which fails every flow case through Assert-Common).
$PortRefRoles = @{
    VerifyAsset = @('ASSET'); CloseAsset = @('ASSET'); ConfigureJob = @('F'); DeriveQ = @('F')
    QueryConfig = @('F|Q'); QueryCounts = @('F|Q'); QueryMembers = @('F|Q'); CloseRef = @('F|Q')
    DeriveC = @('F', 'PS'); TerminateJob = @('Q'); ConfigureProcess = @('PS'); StartS = @('PS')
    Associated = @('PS'); CaptureIn = @('PS'); CaptureOut = @('PS'); CaptureErr = @('PS')
    KillS = @('PS'); DisposeS = @('PS'); WaitExit = @('PS'); ExitCode = @('PS')
    WriteIn = @('IN'); FlushIn = @('IN'); CloseIn = @('IN'); ReadOut = @('OUT'); ReadErr = @('ERR')
}
$AcquisitionRoles = @{
    OpenAsset = 'ASSET'; CreateJob = 'F'; DeriveQ = 'Q'; NewProcess = 'PS'
    CaptureIn = 'IN'; CaptureOut = 'OUT'; CaptureErr = 'ERR'
}
$ClosingPorts = @('CloseAsset', 'CloseRef', 'DisposeS', 'CloseIn')
$QueryPorts = @('QueryConfig', 'QueryCounts', 'QueryMembers')

function Find-FakeRef($w, $Ref) {
    foreach ($k in $w.Known) {
        if (Test-Same $k.Ref $Ref) { return $k }
    }
    return $null
}

function Test-FakeRefs($w, [string]$Name, [object[]]$A) {
    # Returns '' when every reference argument is acceptable, else the violation code.
    if (-not $PortRefRoles.ContainsKey($Name)) { return '' }
    $spec = $PortRefRoles[$Name]
    for ($i = 0; $i -lt $spec.Count; $i++) {
        $arg = $null
        if ($i -lt $A.Count) { $arg = $A[$i] }
        $known = $null
        if ($null -ne $arg) { $known = Find-FakeRef $w $arg }
        if ($null -eq $known) { return 'REF_UNKNOWN' }
        if ($known.Closed) {
            if ($QueryPorts -contains $Name) { return 'QUERY_CLOSED_REF' }
            return 'REF_CLOSED'
        }
        if (($spec[$i] -split '\|') -notcontains $known.Role) { return 'REF_ROLE' }
    }
    return ''
}

function Test-FakeCustody($w, [string]$Name, [object[]]$A) {
    # Where a port verifies/configures/uses an acquisition, H must already hold it in its
    # observable custody (the $C returned by New-W1XCustody), never only in a local.
    $c = $w.Custody
    if ($null -eq $c) { return }
    $ok = $true
    switch ($Name) {
        'VerifyAsset' { $ok = Test-Same $A[0] $c.Asset[[string]$A[1]] }
        'ConfigureJob' { $ok = Test-Same $A[0] $c.F }
        'DeriveQ' { $ok = Test-Same $A[0] $c.F }
        'DeriveC' { $ok = (Test-Same $A[0] $c.F) -and (Test-Same $A[1] $c.PS) }
        'ConfigureProcess' { $ok = Test-Same $A[0] $c.PS }
        'StartS' { $ok = Test-Same $A[0] $c.PS }
        'CaptureIn' { $ok = Test-Same $A[0] $c.PS }
        'CaptureOut' { $ok = Test-Same $A[0] $c.PS }
        'CaptureErr' { $ok = Test-Same $A[0] $c.PS }
        'TerminateJob' { $ok = Test-Same $A[0] $c.Q }
        'WriteIn' { $ok = Test-Same $A[0] $c.In }
        'ReadOut' { $ok = Test-Same $A[0] $c.Out }
        'ReadErr' { $ok = Test-Same $A[0] $c.Err }
    }
    if (-not $ok) { $w.Violations.Add('CUSTODY_NOT_RETAINED ' + $Name) }
}

function Invoke-FakePort([string]$Name, [object[]]$PortArgs) {
    $w = $W1XFakeWorld
    $entry = @{ Name = $Name; Args = $PortArgs; Result = $null }
    $w.Log.Add($entry)
    $refProblem = Test-FakeRefs $w $Name $PortArgs
    if ($refProblem -ne '') {
        $w.Violations.Add($refProblem)
        $bad = New-FakeResult 'UNKNOWN'
        $entry.Result = $bad
        return $bad
    }
    Test-FakeCustody $w $Name $PortArgs
    if ($ClosingPorts -contains $Name) {
        $closing = Find-FakeRef $w $PortArgs[0]
        $closing.Closed = $true  # attempted close: never reusable, whatever the result
    }
    $r = Invoke-FakePortScripted $w $entry $Name $PortArgs
    Register-FakeAcquisition $w $Name $PortArgs $r
    return $r
}

# Role -> Refs slot read by Get-FakeTuple and the flow assertions; ASSET is keyed by kind.
$AcquisitionSlots = @{ F = 'F'; Q = 'Q'; PS = 'PS'; IN = 'In'; OUT = 'Out'; ERR = 'Err' }

function Register-FakeAcquisition($w, [string]$Name, [object[]]$PortArgs, $Raw) {
    # HT-R3/HT-R5: only a positive acquisition carrier becomes knowledge: exact [hashtable] with
    # exactly Status/Ref/Number/Number2, Status exactly the string 'OK', non-null Ref, null
    # numbers. Default OR scripted, the SAME Ref is then synchronized into its role slot. The
    # raw is only read (never normalized or mutated) and the opaque Ref is only stored.
    if (-not $AcquisitionRoles.ContainsKey($Name)) { return }
    if (-not (Test-ExactCarrier $Raw ([hashtable]) @('Status', 'Ref', 'Number', 'Number2'))) { return }
    if (-not (Test-ExactType $Raw.Status ([string])) -or $Raw.Status -cne 'OK') { return }
    if ($null -eq $Raw.Ref -or $null -ne $Raw.Number -or $null -ne $Raw.Number2) { return }
    $role = $AcquisitionRoles[$Name]
    $w.Known.Add(@{ Ref = $Raw.Ref; Role = $role; Closed = $false })
    if ($role -ceq 'ASSET') {
        $w.Assets[[string]$PortArgs[0]] = $Raw.Ref
    } else {
        $w.Refs[$AcquisitionSlots[$role]] = $Raw.Ref
    }
}

function Invoke-FakePortScripted($w, $entry, [string]$Name, [object[]]$PortArgs) {
    $item = 'DEFAULT'
    if ($w.Script.ContainsKey($Name) -and $w.Script[$Name].Count -gt 0) {
        $item = $w.Script[$Name][0]
        $w.Script[$Name].RemoveAt(0)
    }
    if ($item -is [string] -and $item -eq 'THROW') {
        $ex = New-Object System.InvalidOperationException ('fake ordinary fault in ' + $Name)
        $w.Thrown.Add($ex)
        $entry.Result = 'THROW'
        throw $ex
    }
    if ($item -is [string] -and $item -eq 'ARRAY') {
        $entry.Result = 'ARRAY'
        $one = New-FakeResult 'OK' (New-Object object)
        $two = New-FakeResult 'OK' (New-Object object)
        return @($one, $two)
    }
    if ($item -is [string] -and $item -eq 'DEFAULT') {
        $r = Get-FakeDefault $w $Name $PortArgs
    } else {
        $r = $item
    }
    $entry.Result = $r
    return $r
}

function New-FakePorts {
    $ports = @{}
    foreach ($n in $AllPorts) {
        $ports[$n] = [scriptblock]::Create("Invoke-FakePort '$n' `$args")
    }
    return $ports
}

function Invoke-HostFlow($World, [string]$App, [string]$Dir) {
    # Barrier FIRST: no port, ScriptBlock or definition exists before the captured text passes.
    $w1xChecked = Get-W1XCheckedDefinitions
    $W1XFakeWorld = $World
    $hostPorts = New-FakePorts
    $res = & {
        . ([scriptblock]::Create($w1xChecked))
        $custody = New-W1XCustody
        $W1XFakeWorld.Custody = $custody
        $outcome = Invoke-W1XHostLogic $hostPorts $custody $App $Dir
        @{ O = $outcome; C = $custody }
    }
    $arr = @($res)
    Assert-True ($arr.Count -eq 1 -and (Test-ExactType $arr[0] ([hashtable]))) 'OUTPUT_LEAK logic wrote extra pipeline values'
    return $arr[0]
}

function Invoke-SourceFunction([scriptblock]$Call) {
    # Same barrier as Invoke-HostFlow; only the 13 checked logic extents are defined.
    $w1xChecked = Get-W1XCheckedDefinitions
    $res = & {
        . ([scriptblock]::Create($w1xChecked))
        & $Call
    }
    return ,@($res)
}

# ---------------------------------------------------------------- flow assertions

function Get-Calls($w, [string]$Name) {
    return ,@($w.Log | Where-Object { $_.Name -eq $Name })
}

function Get-Index($w, [string]$Name) {
    for ($i = 0; $i -lt $w.Log.Count; $i++) {
        if ($w.Log[$i].Name -eq $Name) { return $i }
    }
    return -1
}

function Test-ArgsContain($Entry, $Obj) {
    foreach ($a in $Entry.Args) {
        if (Test-Same $a $Obj) { return $true }
    }
    return $false
}

function Assert-Cardinality($w) {
    $counts = @{}
    foreach ($e in $w.Log) {
        if ($EffectPorts -notcontains $e.Name) { continue }
        $key = $e.Name
        if (@('OpenAsset') -contains $e.Name) { $key = $e.Name + ':' + [string]$e.Args[0] }
        if (@('VerifyAsset') -contains $e.Name) { $key = $e.Name + ':' + [string]$e.Args[1] }
        if (@('CloseAsset', 'CloseRef') -contains $e.Name -and $e.Args.Count -gt 0 -and $null -ne $e.Args[0]) {
            $key = $e.Name + ':' + [System.Runtime.CompilerServices.RuntimeHelpers]::GetHashCode($e.Args[0])
        }
        if ($counts.ContainsKey($key)) { $counts[$key] = $counts[$key] + 1 } else { $counts[$key] = 1 }
    }
    foreach ($k in $counts.Keys) { Assert-True ($counts[$k] -le 1) "CARDINALITY $k" }
}

function Assert-Common($w, $Res) {
    $o = $Res.O
    Assert-True ((Test-ExactType $o ([string])) -and @('EMITTED', 'EMIT_RAISED', 'RETAIN') -ccontains $o) 'OUTCOME_DOMAIN'
    Assert-True (Test-ExactType $Res.C ([hashtable])) 'CUSTODY_TYPE'
    Assert-True ($w.Violations.Count -eq 0) ('FAKE_VIOLATIONS ' + ($w.Violations -join ','))
    Assert-Cardinality $w
    $emits = (Get-Calls $w 'EmitRecord').Count
    if ($o -eq 'RETAIN') {
        # HT-R8 narrow exception: the ONE EmitRecord attempt may itself have delivered the first
        # control, i.e. the exact four-key CONTROL carrier (non-null Ref, null numbers) whose Ref
        # is the SAME object as FirstControl, with no effect port after it and no fake-confirmed
        # emission. Any other emission attempt on RETAIN stays rejected.
        $retainOk = ($emits -eq 0)
        if ($emits -eq 1) {
            $idx = Get-Index $w 'EmitRecord'
            $r = $w.Log[$idx].Result
            $carrier = (Test-ExactCarrier $r ([hashtable]) @('Status', 'Ref', 'Number', 'Number2')) -and
                (Test-ExactType $r.Status ([string])) -and $r.Status -ceq 'CONTROL' -and $null -ne $r.Ref -and $null -eq $r.Number -and $null -eq $r.Number2
            $sameControl = $carrier -and (Test-Same $Res.C['FirstControl'] $r.Ref)
            $laterEffect = $false
            for ($i = $idx + 1; $i -lt $w.Log.Count; $i++) {
                if ($EffectPorts -contains $w.Log[$i].Name) { $laterEffect = $true }
            }
            $retainOk = $sameControl -and -not $laterEffect -and $w.Emitted.Count -eq 0
        }
        Assert-True $retainOk 'RETAIN_WITHOUT_EMISSION'
    }
    if ($o -ne 'RETAIN') { Assert-True ($emits -eq 1) 'ONE_EMISSION_ATTEMPT' }
}

function Get-OneRecord($w) {
    Assert-True ($w.Emitted.Count -eq 1) 'EXACTLY_ONE_RECORD'
    $line = $w.Emitted[0]
    Assert-True (Test-ExactType $line ([string])) 'RECORD_LINE_TYPE'
    Assert-True ($line.Length -ge 1 -and $line.Length -le 511) 'RECORD_LINE_LENGTH'
    foreach ($ch in $line.ToCharArray()) {
        Assert-True ([int]$ch -ge 32 -and [int]$ch -le 126) 'RECORD_ASCII_NO_LF'
    }
    $obj = ConvertFrom-Json $line
    $names = @($obj.PSObject.Properties | ForEach-Object { $_.Name })
    Assert-True (($names -join ',') -ceq ($RecordKeys -join ',')) 'RECORD_21_KEYS_IN_ORDER'
    Assert-True ($obj.kind -ceq 'W1XJ1' -and $obj.descendants -ceq 'UNKNOWN' -and $obj.gates -ceq 'OPEN') 'RECORD_FIXED_FIELDS'
    return $obj
}

function Assert-Record($Rec, $Expected) {
    foreach ($k in $Expected.Keys) {
        $want = $Expected[$k]
        $got = $Rec.$k
        if ($null -eq $want) {
            Assert-True ($null -eq $got) "RECORD $k expected null"
        } else {
            Assert-True ($null -ne $got -and $got -eq $want) "RECORD $k expected $want got $got"
        }
    }
}

function Assert-NoEffectAfter($w, [int]$Index) {
    for ($i = $Index + 1; $i -lt $w.Log.Count; $i++) {
        Assert-True ($EffectPorts -notcontains $w.Log[$i].Name) ('EFFECT_AFTER ' + $w.Log[$i].Name)
    }
}

function Assert-NotCalled($w, [string[]]$Names) {
    foreach ($n in $Names) { Assert-True ((Get-Calls $w $n).Count -eq 0) "NOT_CALLED $n" }
}

function Assert-Subsequence($w, [string[]]$Names) {
    $j = 0
    foreach ($e in $w.Log) {
        if ($j -lt $Names.Count -and $e.Name -eq $Names[$j]) { $j++ }
    }
    Assert-True ($j -eq $Names.Count) ('ORDER ' + ($Names -join '>'))
}

function Get-ControlIndex($w) {
    for ($i = 0; $i -lt $w.Log.Count; $i++) {
        $r = $w.Log[$i].Result
        if ($r -is [hashtable] -and $r.Status -eq 'CONTROL') { return $i }
    }
    return -1
}

function Add-FlowCase([string]$Name, [scriptblock]$Setup, [scriptblock]$Check, [string]$App, [string]$Dir) {
    if (-not $App) { $App = $FakeApp }
    if (-not $Dir) { $Dir = $FakeDir }
    Register-Case $Name $false {
        Require-Source
        $world = New-FakeWorld
        & $Setup $world
        $res = Invoke-HostFlow $world $App $Dir
        Assert-Common $world $res
        & $Check $world $res.C $res.O
    }
}

# ---------------------------------------------------------------- harness and checker sanities

Register-Case 'qa_edition_windows_powershell_5_1_desktop' $true {
    $v = $PSVersionTable
    Assert-True ($v.PSEdition -eq 'Desktop' -and $v.PSVersion.Major -eq 5 -and $v.PSVersion.Minor -eq 1) 'EDITION'
}

Register-Case 'sanity_pinned_old_sources_read_only' $true {
    $hasher = [System.Security.Cryptography.SHA256]::Create()
    try {
        $s = (($hasher.ComputeHash([System.IO.File]::ReadAllBytes($SMainPath)) | ForEach-Object { $_.ToString('x2') }) -join '')
        $c0 = (($hasher.ComputeHash([System.IO.File]::ReadAllBytes($C0HostPath)) | ForEach-Object { $_.ToString('x2') }) -join '')
    } finally {
        $hasher.Dispose()
    }
    Assert-True ($s -ceq $SMainSha) 'S_MAIN_PIN'
    Assert-True ($c0.StartsWith($C0HostShaPrefix)) 'C0_HOST_PIN_PREFIX'
    Assert-True ($c0 -ceq $C0HostSha) 'C0_HOST_PIN_EXACT'
}

Register-Case 'sanity_checker_accepts_good_fixture' $true {
    $v = Get-W1XViolations $GoodFixture
    Assert-True ($v.Count -eq 0) ('GOOD_REJECTED ' + ($v -join ','))
}

foreach ($bad in $BadFixtures.Keys) {
    $code = $BadFixtures[$bad][0]
    $text = $BadFixtures[$bad][1]
    Register-Case ('sanity_checker_rejects_' + $bad) $true {
        Assert-True ($null -ne $text) 'FIXTURE_ANCHOR'
        # A negative only counts over a VALID base: baseline violations cannot make it pass.
        Assert-True ((Get-W1XViolations $GoodFixture).Count -eq 0) 'BASE_FIXTURE_VALID'
        $v = Get-W1XViolations $text
        Assert-True ($v -contains $code) ("EXPECTED $code GOT " + ($v -join ','))
    }
}

Register-Case 'sanity_checker_accepts_permitted_variants' $true {
    $variant = New-BadFixture $LogicAnchor ("    if (`$null -eq `$C.F) {`n        `$t = 1`n    } elseif (`$i -gt 0) {`n        `$t = 2`n    } else {`n        `$t = 3`n    }`n    `$len = `$text.Length`n    `$first = `$bytes[0]`n    `$kind = 'a' + 'b' + `$hex`n" + $LogicAnchor)
    Assert-True ($null -ne $variant) 'FIXTURE_ANCHOR'
    $v = Get-W1XViolations $variant
    Assert-True ($v.Count -eq 0) ('VARIANT_REJECTED ' + ($v -join ','))
}

Register-Case 'sanity_exact_carrier_helper' $true {
    $keys = @('Status', 'Ref', 'Number', 'Number2')
    Assert-True (Test-ExactCarrier (New-FakeResult 'OK') ([hashtable]) $keys) 'EXACT'
    Assert-True (-not (Test-ExactCarrier @{ Status = 'OK'; Ref = $null; Number = $null } ([hashtable]) $keys)) 'MISSING_KEY'
    Assert-True (-not (Test-ExactCarrier @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null; X = 1 } ([hashtable]) $keys)) 'EXTRA_KEY'
    Assert-True (-not (Test-ExactCarrier @((New-FakeResult 'OK'), (New-FakeResult 'OK')) ([hashtable]) $keys)) 'ARRAY'
    $od = [ordered]@{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null }
    Assert-True (-not (Test-ExactCarrier $od ([hashtable]) $keys)) 'ORDERED_NOT_HASHTABLE'
    Assert-True (-not (Test-ExactCarrier $null ([hashtable]) $keys)) 'NULL'
}

Register-Case 'sanity_fake_control_is_four_key_non_null' $true {
    $c = New-FakeControl
    Assert-True (Test-ExactCarrier $c ([hashtable]) @('Status', 'Ref', 'Number', 'Number2')) 'SHAPE'
    Assert-True ($c.Status -ceq 'CONTROL' -and $null -ne $c.Ref -and $null -eq $c.Number -and $null -eq $c.Number2) 'VALUES'
}

Register-Case 'sanity_fake_read_chunks_split_and_eof' $true {
    $w = New-FakeWorld
    $list = New-Object System.Collections.Generic.List[object]
    $list.Add((Get-AsciiBytes 'abcdef'))
    $buf = New-Object byte[] 25
    $r1 = Read-FakeChunk $w $list @($null, $buf, 0, 4)
    $r2 = Read-FakeChunk $w $list @($null, $buf, 4, 21)
    $r3 = Read-FakeChunk $w $list @($null, $buf, 6, 19)
    Assert-True ($r1.Number -eq 4 -and $r2.Number -eq 2 -and $r3.Number -eq 0) 'COUNTS'
    Assert-True ([System.Text.Encoding]::ASCII.GetString($buf, 0, 6) -ceq 'abcdef') 'BYTES'
    Assert-True ($w.Violations.Count -eq 0) 'NO_VIOLATION'
}

Register-Case 'sanity_entry_accepts_canonical_fixture' $true {
    Assert-True ($null -ne $EntryFixture) 'FIXTURE_ANCHOR'
    $g = Get-W1XViolations $EntryFixture
    Assert-True ($g.Count -eq 0) ('HOST_RULES_REJECTED ' + ($g -join ','))
    $v = Get-W1XEntryViolations $EntryFixture $EntryFixtureSlice
    Assert-True ($v.Count -eq 0) ('ENTRY_REJECTED ' + ($v -join ','))
}

Register-Case 'sanity_entry_rejects_stub_entry' $true {
    # The GOOD fixture's stub entry passes the host rules but is not a complete entry.
    Assert-True ((Get-W1XViolations $GoodFixture).Count -eq 0) 'BASE_FIXTURE_VALID'
    $v = Get-W1XEntryViolations $GoodFixture $EntryFixtureSlice
    Assert-True ($v -contains 'ENTRY_TRY') ('EXPECTED ENTRY_TRY GOT ' + ($v -join ','))
}

foreach ($bad in $BadEntryFixtures.Keys) {
    $code = $BadEntryFixtures[$bad][0]
    $text = $BadEntryFixtures[$bad][1]
    Register-Case ('sanity_entry_rejects_' + $bad) $true {
        Assert-True ($null -ne $text) 'FIXTURE_ANCHOR'
        # Only a VALID canonical base counts: baseline violations cannot make a negative pass.
        Assert-True ((Get-W1XEntryViolations $EntryFixture $EntryFixtureSlice).Count -eq 0) 'BASE_ENTRY_VALID'
        $v = Get-W1XEntryViolations $text $EntryFixtureSlice
        Assert-True ($v -contains $code) ("EXPECTED $code GOT " + ($v -join ','))
    }
}

Register-Case 'sanity_entry_dead_literals_are_not_branches' $true {
    Assert-True ($null -ne $DeadLiteralEntryFixture) 'FIXTURE_ANCHOR'
    Assert-True ((Get-W1XEntryViolations $EntryFixture $EntryFixtureSlice).Count -eq 0) 'BASE_ENTRY_VALID'
    $tk = $null
    $pe = $null
    $ast = [Parser]::ParseInput($DeadLiteralEntryFixture, [ref]$tk, [ref]$pe)
    $entry = @((Get-FunctionDefs $ast) | Where-Object { $_.Name -eq $EntryName })[0]
    $ints = @($entry.Body.FindAll({ param($n) $n -is [ConstantExpressionAst] -and $n.Value -is [int] }, $true) | ForEach-Object { $_.Value })
    # A literal-presence oracle would be satisfied here; the positional checker must not be.
    Assert-True ($ints -contains 0 -and $ints -contains 3 -and $ints -contains $EntryFixtureSlice) 'DEAD_LITERALS_PRESENT'
    $v = Get-W1XEntryViolations $DeadLiteralEntryFixture $EntryFixtureSlice
    Assert-True ($v -contains 'EXIT_EMITTED' -and $v -contains 'EXIT_EMIT_RAISED') ('EXPECTED EXIT_EMITTED,EXIT_EMIT_RAISED GOT ' + ($v -join ','))
}

# ---------------------------------------------------------------- source: static oracles

Register-Case 'src_grammar_function_set_and_logic_rules' $false {
    Require-Source
    $v = Get-W1XViolations $SourceText
    Assert-True ($v.Count -eq 0) ('VIOLATIONS ' + ($v -join ','))
}

Register-Case 'src_local_pattern_and_limit_match_s_main' $false {
    Require-Source
    $sm = [System.IO.File]::ReadAllText($SMainPath)
    $m = [regex]::Match($sm, '(?m)^_LOCAL_PATTERN: Final = r"(.*)"\s*$')
    $l = [regex]::Match($sm, '(?m)^_PATH_LIMIT: Final = (\d+)\s*$')
    Assert-True ($m.Success -and $l.Success) 'S_MAIN_CONSTANTS'
    $f = @((Get-FunctionDefs $SourceAst) | Where-Object { $_.Name -eq 'Test-W1XLocalPath' })[0]
    $strings = @($f.Body.FindAll({ param($n) $n -is [StringConstantExpressionAst] }, $true) | ForEach-Object { $_.Value })
    $ints = @($f.Body.FindAll({ param($n) $n -is [ConstantExpressionAst] -and $n.Value -is [int] }, $true) | ForEach-Object { $_.Value })
    Assert-True ($strings -ccontains $m.Groups[1].Value) 'PATTERN_LITERAL_EQUAL'
    Assert-True ($ints -contains [int]$l.Groups[1].Value) 'PATH_LIMIT_EQUAL'
}

Register-Case 'src_c0_budgets_and_retention_slice' $false {
    Require-Source
    $c0 = [System.IO.File]::ReadAllText($C0HostPath)
    $slices = [regex]::Match($c0, '(?m)^\$PrimarySlices = (\d+)\s*$')
    $sliceMs = [regex]::Match($c0, '(?m)^\$SliceMs = (\d+)\s*$')
    $retain = [regex]::Match($c0, 'WaitForExit\((\d+)\) -and \$p\.HasExited')
    Assert-True ($slices.Success -and $sliceMs.Success -and $retain.Success) 'C0_CONSTANTS'
    $logicInts = New-Object System.Collections.Generic.List[int]
    $entryInts = New-Object System.Collections.Generic.List[int]
    foreach ($f in (Get-FunctionDefs $SourceAst)) {
        $vals = @($f.Body.FindAll({ param($n) $n -is [ConstantExpressionAst] -and $n.Value -is [int] }, $true) | ForEach-Object { $_.Value })
        foreach ($x in $vals) {
            if ($f.Name -eq $EntryName) { $entryInts.Add($x) } else { $logicInts.Add($x) }
        }
    }
    Assert-True ($logicInts -contains [int]$slices.Groups[1].Value) 'PRIMARY_SLICES'
    Assert-True ($logicInts -contains [int]$sliceMs.Groups[1].Value) 'SLICE_MS'
    Assert-True ($entryInts -contains [int]$retain.Groups[1].Value) 'RETENTION_SLICE'
}

Register-Case 'src_entry_destinations_canonical' $false {
    Require-Source
    $c0 = [System.IO.File]::ReadAllText($C0HostPath)
    $retain = [regex]::Match($c0, 'WaitForExit\((\d+)\) -and \$p\.HasExited')
    Assert-True ($retain.Success) 'C0_RETENTION_SLICE'
    $v = Get-W1XEntryViolations $SourceText ([int]$retain.Groups[1].Value)
    Assert-True ($v.Count -eq 0) ('ENTRY_VIOLATIONS ' + ($v -join ','))
}

Register-Case 'src_record_literal_has_21_keys_in_order' $false {
    Require-Source
    $f = @((Get-FunctionDefs $SourceAst) | Where-Object { $_.Name -eq 'New-W1XRecord' })[0]
    $lits = @($f.Body.FindAll({ param($n) $n -is [ConvertExpressionAst] -and $n.Type.TypeName.FullName -eq 'ordered' -and $n.Child -is [HashtableAst] }, $true))
    Assert-True ($lits.Count -eq 1) 'ONE_ORDERED_LITERAL'
    $keys = @($lits[0].Child.KeyValuePairs | ForEach-Object { $_.Item1.Value })
    Assert-True (($keys -join ',') -ceq ($RecordKeys -join ',')) 'KEYS'
}

# ---------------------------------------------------------------- source: pure functions

Register-Case 'src_custody_defaults_exact' $false {
    Require-Source
    $out = Invoke-SourceFunction { New-W1XCustody }
    Assert-True ($out.Count -eq 1) 'ONE_VALUE'
    $c = $out[0]
    $keys = @($CustodyDefaults.Keys) + @('Asset', 'AssetState')
    Assert-True (Test-ExactCarrier $c ([hashtable]) $keys) 'CUSTODY_KEYS'
    foreach ($k in $CustodyDefaults.Keys) {
        $want = $CustodyDefaults[$k]
        if ($null -eq $want) {
            Assert-True ($null -eq $c[$k]) "DEFAULT $k"
        } else {
            Assert-True ($c[$k].GetType() -eq $want.GetType() -and $c[$k] -eq $want) "DEFAULT $k"
        }
    }
    Assert-True (Test-ExactCarrier $c.Asset ([hashtable]) $AssetKinds) 'ASSET_KEYS'
    Assert-True (Test-ExactCarrier $c.AssetState ([hashtable]) $AssetKinds) 'ASSET_STATE_KEYS'
    foreach ($k in $AssetKinds) {
        Assert-True ($null -eq $c.Asset[$k] -and $c.AssetState[$k] -ceq 'NONE') "ASSET_DEFAULT $k"
    }
}

Register-Case 'src_local_path_domain' $false {
    Require-Source
    $good = @('C:\w1fake\host', 'C:/w1fake', 'z:\a b\c', ('C:\' + ('a' * 1021)))
    $bad = @('', 'w1fake', 'C:', 'xC:\a', 'C:\a"b', "C:\a`rb", "C:\a`nb", ("C:\a" + [char]0 + 'b'), '\\server\share', ('C:\' + ('a' * 1022)))
    foreach ($s in $good) {
        $r = Invoke-SourceFunction { Test-W1XLocalPath $s }
        Assert-True ($r.Count -eq 1 -and (Test-ExactType $r[0] ([bool])) -and $r[0]) "ACCEPT $($s.Length)"
    }
    foreach ($s in $bad) {
        $r = Invoke-SourceFunction { Test-W1XLocalPath $s }
        Assert-True ($r.Count -eq 1 -and (Test-ExactType $r[0] ([bool])) -and -not $r[0]) "REJECT $($s.Length)"
    }
}

Register-Case 'src_releasable_tuples' $false {
    Require-Source
    $cases = @(
        @(@{ Valid = $true; Total = 0; Active = 0; Members = 0 }, $true),
        @(@{ Valid = $true; Total = 1; Active = 0; Members = 0 }, $true),
        @(@{ Valid = $true; Total = 2; Active = 0; Members = 0 }, $true),
        @(@{ Valid = $true; Total = 1; Active = 1; Members = 1 }, $false),
        @(@{ Valid = $false; Total = $null; Active = $null; Members = $null }, $false)
    )
    foreach ($c in $cases) {
        $t = $c[0]
        $r = Invoke-SourceFunction { Test-W1XReleasable $t }
        Assert-True ($r.Count -eq 1 -and (Test-ExactType $r[0] ([bool])) -and $r[0] -eq $c[1]) ("TUPLE " + $t.Total + $t.Active + $t.Members)
    }
}

Register-Case 'src_record_coherence_rejects_incoherent' $false {
    Require-Source
    $rec = [ordered]@{}
    foreach ($k in $RecordKeys) { $rec[$k] = $null }
    $rec.kind = 'W1XJ1'; $rec.status = 'REFUSED'; $rec.error = 'XJOB_CREATE'; $rec.xjob = 0
    $rec.pre = 'NOT_RUN'; $rec.s_start = 'NONE'; $rec.xfer = 'NOT_ATTEMPTED'; $rec.ack = 'NONE'
    $rec.s_exit = 'NONE'; $rec.fallback = 0; $rec.run = 'NOT_RUN'; $rec.xterm = 'NOT_REQUESTED'
    $rec.xclose = 'NO_JOB'; $rec.disposed = 0; $rec.assets_closed = 1
    $rec.descendants = 'UNKNOWN'; $rec.gates = 'OPEN'
    $ok = Invoke-SourceFunction { Test-W1XRecordCoherence $rec }
    Assert-True ($ok.Count -eq 1 -and (Test-ExactType $ok[0] ([bool])) -and $ok[0]) 'COHERENT_ACCEPTED'
    $rec.xjob = 1
    $bad = Invoke-SourceFunction { Test-W1XRecordCoherence $rec }
    Assert-True ($bad.Count -eq 1 -and (Test-ExactType $bad[0] ([bool])) -and -not $bad[0]) 'NO_JOB_WITH_XJOB1_REJECTED'
    $rec.xjob = 0; $rec.xclose = 'PRE_START'; $rec.s_start = 'TRUE'
    $bad2 = Invoke-SourceFunction { Test-W1XRecordCoherence $rec }
    Assert-True ($bad2.Count -eq 1 -and -not $bad2[0]) 'PRE_START_WITH_START_REJECTED'
}

Register-Case 'src_port_carrier_and_second_control' $false {
    Require-Source
    $W1XFakeWorld = New-FakeWorld
    $first = New-FakeControl
    $second = New-FakeControl
    Add-Script $W1XFakeWorld 'Sleep' $first
    Add-Script $W1XFakeWorld 'Sleep' $second
    $ports = New-FakePorts
    $w1xChecked = Get-W1XCheckedDefinitions
    $res = & {
        . ([scriptblock]::Create($w1xChecked))
        $c = New-W1XCustody
        $a = Invoke-W1XPort $ports $c 'Sleep' @(1)
        $b = Invoke-W1XPort $ports $c 'Sleep' @(1)
        @{ A = $a; B = $b; C = $c }
    }
    $one = @($res)
    Assert-True ($one.Count -eq 1) 'ONE_VALUE'
    $keys = @('Status', 'Ref', 'Number', 'Number2')
    Assert-True (Test-ExactCarrier $one[0].A ([hashtable]) $keys) 'CARRIER_A'
    Assert-True ($one[0].A.Status -ceq 'CONTROL' -and $one[0].B.Status -ceq 'CONTROL') 'CONTROL_STATUS'
    Assert-True (Test-Same $one[0].C.FirstControl $first.Ref) 'FIRST_CONTROL_KEPT'
    Assert-True ($one[0].C.FirstError -ceq 'CONTROL') 'CONTROL_CATEGORY'
}

# ---------------------------------------------------------------- source: positive path and CValue

$PassRecord = @{
    status = 'PASS'; error = 'NONE'; xjob = 1; pre = 'OK'; s_start = 'TRUE'; xfer = 'ACKED'
    ack = 'ADOPTED'; s_exit = 'NATURAL'; s_code = 0; fallback = 0; run = 'ACTIVE'
    post_total = 1; post_active = 0; post_members = 0; xterm = 'NOT_REQUESTED'
    xclose = 'POST_S'; disposed = 1; assets_closed = 1
}

Add-FlowCase 'flow_pass_natural' { param($w) } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'EMITTED') 'EMITTED'
    Assert-Record (Get-OneRecord $w) $PassRecord
    Assert-Subsequence $w @(
        'OpenAsset', 'VerifyAsset', 'BindNative', 'CreateJob', 'ConfigureJob', 'DeriveQ',
        'NewProcess', 'ConfigureProcess', 'StartS', 'Associated', 'CaptureIn', 'CaptureOut',
        'CaptureErr', 'DeriveC', 'WriteIn', 'FlushIn', 'CloseIn', 'CloseRef', 'ReadOut',
        'WaitExit', 'ExitCode', 'CloseRef', 'DisposeS', 'CloseAsset', 'EmitRecord'
    )
    $kinds = @((Get-Calls $w 'OpenAsset') | ForEach-Object { [string]$_.Args[0] })
    Assert-True ((($kinds | Sort-Object) -join ',') -ceq ((@($AssetKinds) | Sort-Object) -join ',')) 'ASSET_KINDS'
    Assert-True ((Get-Calls $w 'CloseAsset').Count -eq 5) 'FIVE_ASSETS_CLOSED'
    $closes = Get-Calls $w 'CloseRef'
    Assert-True ($closes.Count -eq 2 -and (Test-Same $closes[0].Args[0] $w.Refs['F']) -and (Test-Same $closes[1].Args[0] $w.Refs['Q'])) 'F_THEN_Q'
    $disposeCalls = Get-Calls $w 'DisposeS'
    $disposedRef = $disposeCalls[0].Args[0]
    Assert-True (Test-Same $disposedRef $w.Refs['PS']) 'DISPOSE_PS'
    $expectedArgs = '-I -B -S "' + $FakeDir + '\' + $SMainName + '" "' + $FakeApp + '" "' + $FakeDir + '"'
    Assert-True ($w.Arguments -ceq $expectedArgs) 'S_ARGUMENTS'
    Assert-True ($w.Written.Count -eq 1) 'ONE_WRITE'
    Assert-True ([System.Text.Encoding]::ASCII.GetString($w.Written[0].Bytes) -ceq "W1XT1 3039`n") 'W1XT1_BYTES'
    Assert-True ($w.Written[0].BufferLength -eq 23) 'WRITE_BUFFER_23'
    $live = (Get-Calls $w 'ReadOut')[0]
    Assert-True ($live.Args[1].Length -eq 25 -and $live.Args[2] -eq 0 -and $live.Args[3] -eq 25) 'ACK_SENTINEL_25'
    foreach ($wc in (Get-Calls $w 'WaitExit')) { Assert-True ($wc.Args[1] -eq 500) 'WAIT_SLICE' }
    Assert-True ($c.FState -ceq 'CLOSED' -and $c.QState -ceq 'CLOSED' -and $c.PSState -ceq 'DISPOSED') 'CUSTODY_RELEASED'
    Assert-True ($null -eq $c.FirstFault -and $null -eq $c.FirstControl) 'NO_FIRST_OBJECTS'
}

Add-FlowCase 'flow_directory_trailing_backslash_quoting' { param($w) } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'EMITTED') 'EMITTED'
    Assert-True ($w.Arguments.EndsWith(' "' + $FakeDir + '\\"')) 'TRAILING_BACKSLASH_DOUBLED'
} $FakeApp ($FakeDir + '\')

$Boundaries = [ordered]@{
    'flow_cvalue_2p63_minus_1' = @('9223372036854775807', '7fffffffffffffff')
    'flow_cvalue_2p63'         = @('9223372036854775808', '8000000000000000')
    'flow_cvalue_2p64_minus_2' = @('18446744073709551614', 'fffffffffffffffe')
}
foreach ($bn in $Boundaries.Keys) {
    $dec = $Boundaries[$bn][0]
    $hex = $Boundaries[$bn][1]
    Add-FlowCase $bn { param($w) $w.CValue = [UInt64]::Parse($dec) } {
        param($w, $c, $o)
        Assert-True ($o -ceq 'EMITTED') 'EMITTED'
        $text = [System.Text.Encoding]::ASCII.GetString($w.Written[0].Bytes)
        Assert-True ($text -ceq ('W1XT1 ' + $hex + "`n")) "HEX $hex"
        Assert-True ($w.Written[0].Bytes.Length -le 23) 'MAX_23'
        Assert-True ((Test-ExactType $c.CValue ([UInt64])) -and $c.CValue -eq [UInt64]::Parse($dec)) 'CVALUE_KEPT'
    }
}

# ---------------------------------------------------------------- source: preflight, bind, create

Add-FlowCase 'flow_preflight_absent_first_asset' { param($w) Add-Script $w 'OpenAsset' (New-FakeResult 'ABSENT') } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'EMITTED') 'EMITTED'
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'ASSET'; xjob = 0; xclose = 'NO_JOB'; assets_closed = 1; s_start = 'NONE' }
    Assert-NotCalled $w @('CloseAsset', 'BindNative', 'CreateJob')
    Assert-True ((Get-Calls $w 'OpenAsset').Count -eq 1) 'STOPS_AT_FIRST'
}

Add-FlowCase 'flow_preflight_absent_after_two_open' {
    param($w)
    Add-Script $w 'OpenAsset' 'DEFAULT'
    Add-Script $w 'OpenAsset' 'DEFAULT'
    Add-Script $w 'OpenAsset' (New-FakeResult 'ABSENT')
} {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'ASSET'; xclose = 'NO_JOB'; assets_closed = 1 }
    $closed = Get-Calls $w 'CloseAsset'
    Assert-True ($closed.Count -eq 2) 'ONLY_OPENED_CLOSED'
    foreach ($e in $closed) {
        $hit = $false
        foreach ($k in $w.Assets.Keys) { if (Test-Same $e.Args[0] $w.Assets[$k]) { $hit = $true } }
        Assert-True $hit 'CLOSED_OWN_REF'
    }
    Assert-NotCalled $w @('BindNative')
}

Add-FlowCase 'flow_preflight_verify_mismatch' {
    param($w)
    Add-Script $w 'VerifyAsset' 'DEFAULT'
    Add-Script $w 'VerifyAsset' (New-FakeResult 'MISMATCH')
} {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'ASSET'; xclose = 'NO_JOB'; assets_closed = 1 }
    Assert-True ((Get-Calls $w 'CloseAsset').Count -eq 2) 'MISMATCHED_ASSET_ALSO_CLOSED'
}

Add-FlowCase 'flow_preflight_open_unknown_retains' { param($w) Add-Script $w 'OpenAsset' 'DEFAULT'; Add-Script $w 'OpenAsset' 'THROW' } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-NotCalled $w @('CloseAsset', 'BindNative')
    Assert-True ($c.FirstError -ceq 'INTERNAL') 'INTERNAL'
    Assert-True (Test-Same $c.FirstFault $w.Thrown[0]) 'FIRST_FAULT_IDENTITY'
}

Add-FlowCase 'flow_preflight_verify_unknown_retains' { param($w) Add-Script $w 'VerifyAsset' (New-FakeResult 'UNKNOWN') } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-NotCalled $w @('CloseAsset', 'BindNative')
}

Add-FlowCase 'flow_preflight_close_raised_retains' {
    param($w)
    Add-Script $w 'OpenAsset' 'DEFAULT'
    Add-Script $w 'OpenAsset' (New-FakeResult 'ABSENT')
    Add-Script $w 'CloseAsset' (New-FakeResult 'RAISED')
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-NotCalled $w @('BindNative')
}

Add-FlowCase 'flow_input_directory_refused' { param($w) } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'PARAM'; xjob = 0; xclose = 'NO_JOB'; assets_closed = 1 }
    Assert-NotCalled $w @('BindNative', 'CreateJob')
    Assert-True ((Get-Calls $w 'CloseAsset').Count -eq 5) 'ASSETS_CLOSED'
} $FakeApp 'w1fake-relative'

Add-FlowCase 'flow_bind_failed' { param($w) Add-Script $w 'BindNative' (New-FakeResult 'FAILED') } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'INTERNAL'; xjob = 0; xclose = 'NO_JOB'; assets_closed = 1 }
    Assert-NotCalled $w @('CreateJob')
}

Add-FlowCase 'flow_bind_unknown' { param($w) Add-Script $w 'BindNative' 'THROW' } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'INTERNAL'; xclose = 'NO_JOB' }
    Assert-NotCalled $w @('CreateJob')
}

Add-FlowCase 'flow_create_failed_no_job' { param($w) Add-Script $w 'CreateJob' (New-FakeResult 'FAILED') } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'XJOB_CREATE'; xjob = 0; xclose = 'NO_JOB'; pre = 'NOT_RUN'; assets_closed = 1 }
    Assert-NotCalled $w @('ConfigureJob', 'DeriveQ', 'CloseRef')
}

Add-FlowCase 'flow_create_unknown_declared_residue' { param($w) Add-Script $w 'CreateJob' 'THROW' } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'XJOB_CREATE'; xjob = 0; xclose = 'NO_JOB' }
    Assert-NotCalled $w @('ConfigureJob', 'CloseRef')
    Assert-True ($null -eq $c.F) 'NO_F_INVENTED'
}

# ---------------------------------------------------------------- source: pre-Start branch (6.A)

Add-FlowCase 'flow_pre_mismatch_q_known_f_then_q' { param($w) Add-Script $w 'QueryConfig' (New-FakeResult 'MISMATCH') } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'XJOB_CONFIG'; xjob = 1; pre = 'MISMATCH'; xclose = 'PRE_START'; s_start = 'NONE'; post_total = $null; assets_closed = 1 }
    $closes = Get-Calls $w 'CloseRef'
    Assert-True ($closes.Count -eq 2 -and (Test-Same $closes[0].Args[0] $w.Refs['F']) -and (Test-Same $closes[1].Args[0] $w.Refs['Q'])) 'F_THEN_Q'
    Assert-Subsequence $w @('DeriveQ', 'QueryCounts', 'CloseRef', 'CloseRef', 'CloseAsset', 'EmitRecord')
    Assert-NotCalled $w @('NewProcess', 'StartS')
}

Add-FlowCase 'flow_pre_q_refused_closes_f_only' { param($w) Add-Script $w 'DeriveQ' (New-FakeResult 'REFUSED') } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'XJOB_ATTENUATE'; xclose = 'PRE_START' }
    $closes = Get-Calls $w 'CloseRef'
    Assert-True ($closes.Count -eq 1 -and (Test-Same $closes[0].Args[0] $w.Refs['F'])) 'F_ONLY'
    Assert-NotCalled $w @('NewProcess')
}

Add-FlowCase 'flow_pre_q_unknown_never_used' { param($w) Add-Script $w 'DeriveQ' 'THROW' } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'XJOB_ATTENUATE'; xclose = 'PRE_START' }
    Assert-True ($c.QState -ceq 'UNKNOWN' -and $null -eq $c.Q) 'Q_UNKNOWN'
    Assert-True ((Get-Calls $w 'CloseRef').Count -eq 1) 'F_ONLY'
}

Add-FlowCase 'flow_pre_reread_nonpositive_retains' {
    param($w)
    Add-Script $w 'QueryConfig' (New-FakeResult 'MISMATCH')
    Add-Script $w 'QueryCounts' 'DEFAULT'
    Add-Script $w 'QueryCounts' (New-FakeResult 'OK' $null ([int]1) ([int]0))
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-NotCalled $w @('CloseRef', 'CloseAsset')
}

Add-FlowCase 'flow_newprocess_unknown_retains_no_release' { param($w) Add-Script $w 'NewProcess' 'THROW' } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-True ($c.PSState -ceq 'UNKNOWN') 'PS_UNKNOWN'
    Assert-NotCalled $w @('ConfigureProcess', 'DisposeS', 'CloseRef', 'CloseAsset')
}

Add-FlowCase 'flow_configureprocess_failed_prestart_release' { param($w) Add-Script $w 'ConfigureProcess' (New-FakeResult 'FAILED') } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; error = 'S_START'; xclose = 'PRE_START'; s_start = 'NONE'; assets_closed = 1 }
    Assert-Subsequence $w @('ConfigureProcess', 'QueryCounts', 'CloseRef', 'CloseRef', 'DisposeS', 'CloseAsset', 'EmitRecord')
    $disposeCalls = Get-Calls $w 'DisposeS'
    $disposedRef = $disposeCalls[0].Args[0]
    Assert-True (Test-Same $disposedRef $w.Refs['PS']) 'NEVER_STARTED_PS_DISPOSED'
    Assert-NotCalled $w @('StartS')
}

Add-FlowCase 'flow_configureprocess_unknown_retains' { param($w) Add-Script $w 'ConfigureProcess' 'THROW' } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-NotCalled $w @('StartS', 'DisposeS', 'CloseRef')
}

Add-FlowCase 'flow_prestart_f_close_raised_keeps_q' {
    param($w)
    Add-Script $w 'QueryConfig' (New-FakeResult 'MISMATCH')
    Add-Script $w 'CloseRef' (New-FakeResult 'RAISED')
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-True ($c.FState -ceq 'CLOSE_RAISED' -and (Test-Same $c.F $w.Refs['F'])) 'F_RETAINED'
    Assert-True ($c.FirstError -ceq 'XJOB_CONFIG') 'FIRST_CATEGORY_KEPT'
    Assert-True ((Get-Calls $w 'CloseRef').Count -eq 1) 'NO_Q_CLOSE'
    Assert-NotCalled $w @('CloseAsset')
}

Add-FlowCase 'flow_prestart_q_close_raised_stops' {
    param($w)
    Add-Script $w 'ConfigureProcess' (New-FakeResult 'FAILED')
    Add-Script $w 'CloseRef' 'DEFAULT'
    Add-Script $w 'CloseRef' (New-FakeResult 'RAISED')
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-NotCalled $w @('DisposeS', 'CloseAsset')
}

Add-FlowCase 'flow_prestart_dispose_raised_stops' {
    param($w)
    Add-Script $w 'ConfigureProcess' (New-FakeResult 'FAILED')
    Add-Script $w 'DisposeS' (New-FakeResult 'RAISED')
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-NotCalled $w @('CloseAsset')
}

Add-FlowCase 'flow_prestart_asset_close_raised_retains' {
    param($w)
    Add-Script $w 'QueryConfig' (New-FakeResult 'MISMATCH')
    Add-Script $w 'CloseAsset' (New-FakeResult 'RAISED')
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
}

# ---------------------------------------------------------------- source: start and streams

$StartForms = [ordered]@{
    'flow_start_false_uncertain'       = @('StartS', (New-FakeResult 'FALSE'))
    'flow_start_raised_uncertain'      = @('StartS', 'THROW')
    'flow_start_not_associated'        = @('Associated', (New-FakeResult 'FALSE'))
}
foreach ($sn in $StartForms.Keys) {
    $port = $StartForms[$sn][0]
    $item = $StartForms[$sn][1]
    Add-FlowCase $sn { param($w) Add-Script $w $port $item } {
        param($w, $c, $o)
        Assert-True ($o -ceq 'RETAIN') 'RETAIN'
        Assert-True ($c.Start -ceq 'UNCERTAIN') 'START_UNCERTAIN'
        Assert-NotCalled $w @('CaptureIn', 'DeriveC', 'CloseIn', 'DisposeS', 'CloseRef', 'KillS')
    }
}

$CaptureForms = [ordered]@{ 'CaptureIn' = @('CaptureOut', 'CaptureErr'); 'CaptureOut' = @('CaptureErr'); 'CaptureErr' = @() }
foreach ($cp in $CaptureForms.Keys) {
    $later = $CaptureForms[$cp]
    Add-FlowCase ('flow_capture_unknown_' + $cp) { param($w) Add-Script $w $cp 'THROW' } {
        param($w, $c, $o)
        Assert-True ($o -ceq 'RETAIN') 'RETAIN'
        Assert-True ($c.Streams -ceq 'UNKNOWN' -and $c.CState -ceq 'NOT_ATTEMPTED') 'STREAMS_UNKNOWN'
        Assert-NotCalled $w ($later + @('DeriveC', 'WriteIn', 'FlushIn', 'CloseIn', 'WaitExit', 'KillS', 'ReadOut', 'ReadErr', 'DisposeS', 'CloseRef'))
    }
}

# ---------------------------------------------------------------- source: transfer

Add-FlowCase 'flow_derivec_refused' {
    param($w)
    Add-Script $w 'DeriveC' (New-FakeResult 'REFUSED')
    $w.OutChunks.Clear()
    $w.OutChunks.Add((Get-AsciiBytes "W1XA1 REFUSED INPUT`n"))
} {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'FAIL'; error = 'DUP_REFUSED'; xfer = 'REFUSED_NO_EFFECT'; ack = 'NONE'; xclose = 'POST_S' }
    Assert-NotCalled $w @('WriteIn', 'FlushIn')
    Assert-True ((Get-Calls $w 'CloseIn').Count -eq 1) 'ONE_CLOSEIN'
    Assert-True ($c.Unconfirmed -and -not $c.OutExtra) 'UNCONFIRMED_NOT_EXTRA'
}

Add-FlowCase 'flow_derivec_unknown' { param($w) Add-Script $w 'DeriveC' 'THROW' } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'UNKNOWN'; error = 'XFER_UNKNOWN'; xfer = 'UNKNOWN'; ack = 'NONE' }
    Assert-NotCalled $w @('WriteIn')
    Assert-True ((Get-Calls $w 'CloseIn').Count -eq 1) 'ONE_CLOSEIN'
}

$WriteSteps = [ordered]@{ 'WriteIn' = @('FlushIn'); 'FlushIn' = @(); 'CloseIn' = @() }
foreach ($ws in $WriteSteps.Keys) {
    $skipped = $WriteSteps[$ws]
    Add-FlowCase ('flow_write_raised_at_' + $ws) { param($w) Add-Script $w $ws (New-FakeResult 'RAISED') } {
        param($w, $c, $o)
        Assert-Record (Get-OneRecord $w) @{ status = 'UNKNOWN'; error = 'XFER_UNKNOWN'; xfer = 'UNKNOWN'; ack = 'NONE' }
        Assert-NotCalled $w $skipped
        Assert-True ((Get-Calls $w 'CloseIn').Count -eq 1) 'ONE_CLOSEIN_NO_RETRY'
        Assert-True ((Get-Calls $w 'WriteIn').Count -eq 1) 'ONE_WRITE_NO_RETRY'
        $firstRead = Get-Index $w 'ReadOut'
        Assert-True ($firstRead -gt (Get-Index $w 'WaitExit')) 'NO_LIVE_ACK_READ'
        Assert-True ($c.Unconfirmed) 'POST_EXIT_REPLY_UNCONFIRMED'
    }
}

Add-FlowCase 'flow_f_close_raised_after_c' {
    param($w)
    Add-Script $w 'CloseRef' (New-FakeResult 'RAISED')
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-True ($c.FState -ceq 'CLOSE_RAISED' -and (Test-Same $c.F $w.Refs['F'])) 'F_RETAINED'
    $idx = Get-Index $w 'CloseRef'
    for ($i = $idx + 1; $i -lt $w.Log.Count; $i++) {
        Assert-True (-not (Test-ArgsContain $w.Log[$i] $w.Refs['F'])) 'F_NEVER_REUSED'
    }
    Assert-True ((Get-Calls $w 'CloseRef').Count -eq 1) 'NO_Q_CLOSE'
    Assert-NotCalled $w @('DisposeS', 'CloseAsset')
}

# ---------------------------------------------------------------- source: live ack

$AckForms = [ordered]@{
    'flow_ack_fragmented'        = @(@('W1X', 'A1 ADO', "PTED`n"), 'PASS', 'NONE', 'ADOPTED')
    'flow_ack_lf_then_extra'     = @(@("W1XA1 ADOPTED`nZZ"), 'FAIL', 'OUT_EXTRA', 'ADOPTED')
    'flow_ack_25_without_lf'     = @(@(('A' * 30)), 'UNKNOWN', 'ACK_MALFORMED', 'MALFORMED')
    'flow_ack_eof_zero'          = @(@(), 'UNKNOWN', 'ACK_MISSING', 'MISSING')
    'flow_ack_eof_after_bytes'   = @(@('W1XA1'), 'UNKNOWN', 'ACK_MALFORMED', 'MALFORMED')
    'flow_ack_cr'                = @(@("W1XA1 ADOPTED`r`n"), 'UNKNOWN', 'ACK_MALFORMED', 'MALFORMED')
    'flow_ack_unknown_category'  = @(@("W1XA1 REFUSED FOO`n"), 'UNKNOWN', 'ACK_MALFORMED', 'MALFORMED')
    'flow_ack_refused_valid'     = @(@("W1XA1 REFUSED QUERY`n"), 'FAIL', 'ACK_REFUSED', 'REFUSED')
}
foreach ($an in $AckForms.Keys) {
    $chunks = $AckForms[$an][0]
    $status = $AckForms[$an][1]
    $err = $AckForms[$an][2]
    $ack = $AckForms[$an][3]
    Add-FlowCase $an {
        param($w)
        $w.OutChunks.Clear()
        foreach ($ch in $chunks) { $w.OutChunks.Add((Get-AsciiBytes $ch)) }
    } {
        param($w, $c, $o)
        Assert-Record (Get-OneRecord $w) @{ status = $status; error = $err; ack = $ack }
        $reads = @((Get-Calls $w 'ReadOut') | Where-Object { $_.Args[1].Length -eq 25 })
        Assert-True ($reads.Count -ge 1 -and $reads[0].Args[3] -eq 25) 'FIRST_REQUEST_25'
        $sum = 0
        foreach ($r in $reads) {
            Assert-True ($r.Args[2] -eq $sum -and $r.Args[3] -eq 25 - $sum) 'ONLY_MISSING_UP_TO_25'
            if ($r.Result.Number -is [int]) { $sum = $sum + $r.Result.Number }
        }
    }
}

$AckFaults = [ordered]@{
    'flow_ack_read_raised'        = 'RAISED'
    'flow_ack_read_invalid'       = 'INVALID'
    'flow_ack_number_missing'     = 'NONUMBER'
    'flow_ack_number_wrong_type'  = 'LONGNUMBER'
    'flow_ack_number_over_count'  = 'OVERCOUNT'
}
foreach ($af in $AckFaults.Keys) {
    $tag = $AckFaults[$af]
    Add-FlowCase $af { param($w) $w.OutChunks.Clear(); $w.OutChunks.Add($tag) } {
        param($w, $c, $o)
        Assert-Record (Get-OneRecord $w) @{ status = 'UNKNOWN'; ack = 'MALFORMED'; xfer = 'WRITTEN' }
        Assert-True ($c.Ack -ceq 'MALFORMED') 'ACK_MALFORMED_SLOT'
    }
}

# ---------------------------------------------------------------- source: post-exit reading (8.3)

$UnconfirmedForms = [ordered]@{
    'flow_unconfirmed_adopted_not_extra'  = @(@("W1XA1 ADOPTED`n"), $true, $false)
    'flow_unconfirmed_refused_not_extra'  = @(@("W1XA1 REFUSED INPUT`n"), $true, $false)
    'flow_unconfirmed_garbage_is_extra'   = @(@("garbage`n"), $false, $true)
    'flow_unconfirmed_extra_after_reply'  = @(@("W1XA1 ADOPTED`nX"), $true, $true)
    'flow_unconfirmed_missing'            = @(@(), $false, $false)
}
foreach ($un in $UnconfirmedForms.Keys) {
    $chunks = $UnconfirmedForms[$un][0]
    $unc = $UnconfirmedForms[$un][1]
    $extra = $UnconfirmedForms[$un][2]
    Add-FlowCase $un {
        param($w)
        Add-Script $w 'DeriveC' (New-FakeResult 'REFUSED')
        $w.OutChunks.Clear()
        foreach ($ch in $chunks) { $w.OutChunks.Add((Get-AsciiBytes $ch)) }
    } {
        param($w, $c, $o)
        Assert-Record (Get-OneRecord $w) @{ error = 'DUP_REFUSED'; ack = 'NONE'; xfer = 'REFUSED_NO_EFFECT' }
        Assert-True ($c.Unconfirmed -eq $unc) 'UNCONFIRMED'
        Assert-True ($c.OutExtra -eq $extra) 'OUT_EXTRA'
    }
}

Add-FlowCase 'flow_unconfirmed_fault_no_inference' {
    param($w)
    Add-Script $w 'DeriveC' (New-FakeResult 'REFUSED')
    $w.OutChunks.Clear()
    $w.OutChunks.Add('RAISED')
} {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ error = 'DUP_REFUSED'; status = 'FAIL' }
    Assert-True (-not $c.OutExtra -and -not $c.Unconfirmed) 'NO_INFERENCE'
    Assert-True ((Get-Calls $w 'ReadOut').Count -eq 1) 'NO_FURTHER_OUT_PROBE'
}

$ProbeForms = [ordered]@{
    'flow_probe_out_one_byte'   = @('Out', 'X', 'FAIL', 'OUT_EXTRA')
    'flow_probe_out_raised'     = @('Out', 'RAISED', 'FAIL', 'INTERNAL')
    'flow_probe_out_invalid'    = @('Out', 'INVALID', 'FAIL', 'INTERNAL')
    'flow_probe_err_one_byte'   = @('Err', 'E', 'FAIL', 'STDERR_PRESENT')
    'flow_probe_err_raised'     = @('Err', 'RAISED', 'FAIL', 'INTERNAL')
    'flow_probe_err_invalid'    = @('Err', 'INVALID', 'FAIL', 'INTERNAL')
}
foreach ($pf in $ProbeForms.Keys) {
    $stream = $ProbeForms[$pf][0]
    $chunk = $ProbeForms[$pf][1]
    $status = $ProbeForms[$pf][2]
    $err = $ProbeForms[$pf][3]
    Add-FlowCase $pf {
        param($w)
        $item = $chunk
        if ($chunk.Length -eq 1) { $item = Get-AsciiBytes $chunk }
        if ($stream -eq 'Out') { $w.OutChunks.Add($item) } else { $w.ErrChunks.Add($item) }
    } {
        param($w, $c, $o)
        Assert-Record (Get-OneRecord $w) @{ status = $status; error = $err; xfer = 'ACKED'; ack = 'ADOPTED' }
        if ($err -eq 'INTERNAL') { Assert-True (-not $c.OutExtra -and -not $c.StderrPresent) 'NO_DEFAULT_INFERENCE' }
    }
}

# ---------------------------------------------------------------- source: post-exit lifecycle

Add-FlowCase 'flow_fallback_forced' { param($w) $w.HangUntilKill = $true } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'FORCED'; error = 'S_EXIT_FALLBACK'; s_exit = 'FALLBACK'; fallback = 1; xclose = 'POST_S' }
    $killIdx = Get-Index $w 'KillS'
    $before = @($w.Log | Select-Object -First $killIdx | Where-Object { $_.Name -eq 'WaitExit' })
    Assert-True ($before.Count -eq 30) 'THIRTY_PRIMARY_SLICES'
    Assert-True ((Get-Calls $w 'KillS').Count -eq 1) 'ONE_KILL'
}

Add-FlowCase 'flow_exitcode_unknown_retains' { param($w) Add-Script $w 'ExitCode' 'THROW' } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-NotCalled $w @('DisposeS', 'CloseAsset')
}

Add-FlowCase 'flow_exitcode_nonzero' { param($w) $w.ExitCodeValue = 7 } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'FAIL'; error = 'S_EXIT_CODE'; s_code = 7 }
}

Add-FlowCase 'flow_first_category_kept_exitcode_then_extra' { param($w) $w.ExitCodeValue = 7; $w.OutChunks.Add((Get-AsciiBytes 'X')) } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'FAIL'; error = 'S_EXIT_CODE' }
    Assert-True ($c.OutExtra) 'OUT_EXTRA_STILL_OBSERVED'
}

Add-FlowCase 'flow_post_total_two_releasable' { param($w) $w.Post = @{ Total = 2; Active = 0; Members = 0 } } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'PASS'; post_total = 2; post_active = 0; post_members = 0 }
}

Add-FlowCase 'flow_post_empty_after_acked' { param($w) $w.Post = @{ Total = 0; Active = 0; Members = 0 } } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'FAIL'; error = 'POST_EMPTY'; post_total = 0 }
}

Add-FlowCase 'flow_post_active_one_terminate' { param($w) $w.ActiveUntilTerminate = $true } {
    param($w, $c, $o)
    Assert-Record (Get-OneRecord $w) @{ status = 'FAIL'; error = 'POST_ACTIVE'; xterm = 'RETURNED'; xclose = 'POST_S' }
    $terminateCalls = Get-Calls $w 'TerminateJob'
    Assert-True ($terminateCalls.Count -eq 1) 'ONE_TERMINATE'
    $terminatedRef = $terminateCalls[0].Args[0]
    Assert-True (Test-Same $terminatedRef $w.Refs['Q']) 'TERMINATE_BY_Q'
}

Add-FlowCase 'flow_post_terminate_raised_retains' {
    param($w)
    $w.ActiveUntilTerminate = $true
    Add-Script $w 'TerminateJob' (New-FakeResult 'RAISED')
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-True ((Get-Calls $w 'CloseRef').Count -eq 1) 'Q_NOT_CLOSED'
}

Add-FlowCase 'flow_post_invalid_tuple_retains' {
    param($w)
    # Two positive reads before exit: the pre tuple on F and the informative run tuple on Q.
    for ($i = 0; $i -lt 2; $i++) { Add-Script $w 'QueryCounts' 'DEFAULT' }
    for ($i = 0; $i -lt 200; $i++) { Add-Script $w 'QueryCounts' (New-FakeResult 'FAILED') }
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-NotCalled $w @('DisposeS', 'CloseAsset')
    Assert-True ((Get-Calls $w 'CloseRef').Count -eq 1) 'Q_NOT_CLOSED'
}

Add-FlowCase 'flow_post_q_close_raised' {
    param($w)
    Add-Script $w 'CloseRef' 'DEFAULT'
    Add-Script $w 'CloseRef' (New-FakeResult 'RAISED')
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-True ($c.QState -ceq 'CLOSE_RAISED') 'Q_CLOSE_RAISED'
    Assert-NotCalled $w @('DisposeS', 'CloseAsset')
}

Add-FlowCase 'flow_post_dispose_raised' { param($w) Add-Script $w 'DisposeS' (New-FakeResult 'RAISED') } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-NotCalled $w @('CloseAsset')
}

Add-FlowCase 'flow_post_asset_close_raised' { param($w) Add-Script $w 'CloseAsset' (New-FakeResult 'RAISED') } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
}

Add-FlowCase 'flow_emit_raised_no_retry' { param($w) Add-Script $w 'EmitRecord' (New-FakeResult 'RAISED') } {
    param($w, $c, $o)
    Assert-True ($o -ceq 'EMIT_RAISED') 'EMIT_RAISED'
    Assert-True ((Get-Calls $w 'EmitRecord').Count -eq 1) 'ONE_ATTEMPT'
}

# ---------------------------------------------------------------- source: CONTROL and first objects

$ControlPhases = @(
    @('OpenAsset', 0), @('VerifyAsset', 0), @('BindNative', 0), @('CreateJob', 0), @('ConfigureJob', 0),
    @('QueryConfig', 0), @('DeriveQ', 0), @('NewProcess', 0), @('ConfigureProcess', 0), @('StartS', 0),
    @('Associated', 0), @('CaptureOut', 0), @('DeriveC', 0), @('WriteIn', 0), @('CloseRef', 0),
    @('ReadOut', 0), @('WaitExit', 0), @('ExitCode', 0), @('CloseRef', 1), @('DisposeS', 0),
    @('CloseAsset', 0), @('EmitRecord', 0)
)
foreach ($cpz in $ControlPhases) {
    $port = $cpz[0]
    $skip = $cpz[1]
    Add-FlowCase ('flow_control_at_' + $port + '_' + $skip) {
        param($w)
        for ($i = 0; $i -lt $skip; $i++) { Add-Script $w $port 'DEFAULT' }
        Add-Script $w $port (New-FakeControl)
    } {
        param($w, $c, $o)
        Assert-True ($o -ceq 'RETAIN') 'RETAIN'
        $idx = Get-ControlIndex $w
        Assert-True ($idx -ge 0) 'CONTROL_SEEN'
        Assert-True (Test-Same $c.FirstControl $w.Log[$idx].Result.Ref) 'FIRST_CONTROL_IDENTITY'
        Assert-True ($c.FirstError -ceq 'CONTROL') 'CONTROL_CATEGORY'
        Assert-NoEffectAfter $w $idx
    }
}

$Malformed = [ordered]@{
    'flow_control_malformed_missing_key' = @{ Status = 'CONTROL'; Ref = (New-Object object); Number = $null }
    'flow_control_malformed_extra_key'   = @{ Status = 'CONTROL'; Ref = (New-Object object); Number = $null; Number2 = $null; X = 1 }
    'flow_control_malformed_null_ref'    = @{ Status = 'CONTROL'; Ref = $null; Number = $null; Number2 = $null }
    'flow_control_malformed_number'      = @{ Status = 'CONTROL'; Ref = (New-Object object); Number = [int]1; Number2 = $null }
    'flow_control_malformed_array'       = 'ARRAY'
}
foreach ($mn in $Malformed.Keys) {
    $item = $Malformed[$mn]
    Add-FlowCase $mn { param($w) Add-Script $w 'CreateJob' $item } {
        param($w, $c, $o)
        Assert-True ($null -eq $c.FirstControl) 'NO_INVENTED_CONTROL'
        Assert-Record (Get-OneRecord $w) @{ status = 'REFUSED'; xjob = 0; xclose = 'NO_JOB'; error = 'INTERNAL' }
    }
}

Add-FlowCase 'flow_ordinary_fault_then_control_both_kept' {
    param($w)
    Add-Script $w 'QueryConfig' 'THROW'
    Add-Script $w 'QueryCounts' 'DEFAULT'
    Add-Script $w 'QueryCounts' (New-FakeControl)
} {
    param($w, $c, $o)
    Assert-True ($o -ceq 'RETAIN') 'RETAIN'
    Assert-True (Test-Same $c.FirstFault $w.Thrown[0]) 'FIRST_FAULT_IDENTITY'
    $idx = Get-ControlIndex $w
    Assert-True ($idx -ge 0 -and (Test-Same $c.FirstControl $w.Log[$idx].Result.Ref)) 'FIRST_CONTROL_IDENTITY'
    Assert-True ($c.FirstError -ceq 'XJOB_CONFIG') 'FIRST_CATEGORY_NOT_REPLACED'
    Assert-NoEffectAfter $w $idx
}

# ---------------------------------------------------------------- HT-R1 lot A regressions
# New sanities only. They prepare INERT fixture text exactly as the single capture block
# prepares the real host (parse once, extract the 13 logic extents) into variables that are
# LOCAL to each case body, so the script-level SOURCE_ABSENT state is never touched. The
# EXISTING Invoke-SourceFunction / Invoke-HostFlow / fakes are exercised unchanged; these
# cases are expected to FAIL until the lot B repair (root measures that RED first).

function New-W1XCaptureFixture([string]$Text) {
    # Fixture preparation only: mirrors the capture block, never evaluates anything.
    $tokens = $null
    $errors = $null
    $ast = [Parser]::ParseInput($Text, [ref]$tokens, [ref]$errors)
    $parts = New-Object System.Collections.Generic.List[string]
    foreach ($st in $ast.EndBlock.Statements) {
        if ($st -is [FunctionDefinitionAst] -and $LogicNames -contains $st.Name) {
            $parts.Add($st.Extent.Text)
        }
    }
    $state = 'CAPTURED'
    if ($errors.Count -gt 0) { $state = 'SOURCE_PARSE_FAILED' }
    return @{ State = $state; Text = $Text; Ast = $ast; Definitions = ($parts -join "`n`n") }
}

$RejectedMarker = 'W1XH_REJECTED_BODY_RAN'
$EntryTrapMarker = 'W1XH_ENTRY_TRAP_RAN'
$RejectedPredicateFixture = New-BadFixture "    param([hashtable]`$Tuple)`n    `$ok = `$Tuple.Valid -eq `$true" "    param([hashtable]`$Tuple)`n    Write-Output '$RejectedMarker'`n    `$ok = `$Tuple.Valid -eq `$true"
$RejectedLogicFixture = New-BadFixture $LogicAnchor ("    Write-Output '$RejectedMarker'`n" + $LogicAnchor)
$BenignTrapFixture = New-BadFixture "    `$unused = 1`n" "    `$unused = 1`n    Write-Output '$EntryTrapMarker'`n"

Register-Case 'sanity_gate_source_function_refuses_rejected_text' $true {
    Assert-True ($null -ne $RejectedPredicateFixture) 'FIXTURE_ANCHOR'
    Assert-True ((Get-W1XViolations $RejectedPredicateFixture).Count -gt 0) 'CHECKER_REJECTS_FIXTURE'
    $prep = New-W1XCaptureFixture $RejectedPredicateFixture
    $SourceState = $prep.State
    $SourceText = $prep.Text
    $SourceAst = $prep.Ast
    $SourceDefinitions = $prep.Definitions
    $tuple = @{ Valid = $true; Total = 1; Active = 0; Members = 0 }
    $out = $null
    $err = $null
    try {
        $out = Invoke-SourceFunction { Test-W1XReleasable $tuple }
    } catch {
        $err = $_.Exception.Message
    }
    Assert-True ($err -ceq 'SOURCE_REJECTED') ('GATE_EXPECTED_SOURCE_REJECTED_GOT ' + $err)
    Assert-True (-not (@($out) -ccontains $RejectedMarker)) 'REJECTED_BODY_EXECUTED'
}

Register-Case 'sanity_gate_host_flow_refuses_rejected_text' $true {
    Assert-True ($null -ne $RejectedLogicFixture) 'FIXTURE_ANCHOR'
    Assert-True ((Get-W1XViolations $RejectedLogicFixture).Count -gt 0) 'CHECKER_REJECTS_FIXTURE'
    $prep = New-W1XCaptureFixture $RejectedLogicFixture
    $SourceState = $prep.State
    $SourceText = $prep.Text
    $SourceAst = $prep.Ast
    $SourceDefinitions = $prep.Definitions
    $world = New-FakeWorld
    $res = $null
    $err = $null
    try {
        $res = Invoke-HostFlow $world $FakeApp $FakeDir
    } catch {
        $err = $_.Exception.Message
    }
    Assert-True ($err -ceq 'SOURCE_REJECTED') ('GATE_EXPECTED_SOURCE_REJECTED_GOT ' + $err)
    Assert-True ($null -eq $res) 'NO_FLOW_RESULT'
    Assert-True ($world.Log.Count -eq 0) 'NO_PORT_CALLED'
}

Register-Case 'sanity_gate_benign_runs_only_requested_function' $true {
    Assert-True ($null -ne $BenignTrapFixture) 'FIXTURE_ANCHOR'
    $prep = New-W1XCaptureFixture $BenignTrapFixture
    $SourceState = $prep.State
    $SourceText = $prep.Text
    $SourceAst = $prep.Ast
    $SourceDefinitions = $prep.Definitions
    $tuple = @{ Valid = $true; Total = 1; Active = 0; Members = 0 }
    $out = Invoke-SourceFunction {
        $entryVisible = $null -ne (Get-Command 'Invoke-W1XHostEntry' -CommandType Function -ErrorAction SilentlyContinue)
        $value = Test-W1XReleasable $tuple
        @{ EntryVisible = $entryVisible; Value = $value }
    }
    Assert-True ($out.Count -eq 1 -and (Test-ExactType $out[0] ([hashtable]))) 'ONE_VALUE_NO_LEAK'
    Assert-True (-not (@($out) -ccontains $EntryTrapMarker)) 'ENTRY_TRAP_RAN'
    Assert-True (-not $out[0].EntryVisible) 'ENTRY_NOT_DEFINED'
    Assert-True ((Test-ExactType $out[0].Value ([bool])) -and $out[0].Value) 'REQUESTED_FUNCTION_RAN'
}

Register-Case 'sanity_fake_query_after_closeref_is_unknown' $true {
    $W1XFakeWorld = New-FakeWorld
    $created = Invoke-FakePort 'CreateJob' @()
    $f = $created.Ref
    $closed = Invoke-FakePort 'CloseRef' @($f)
    Assert-True ($closed.Status -ceq 'CLOSED') 'CLOSED_FIRST'
    $q = Invoke-FakePort 'QueryCounts' @($f)
    Assert-True (Test-ExactCarrier $q ([hashtable]) @('Status', 'Ref', 'Number', 'Number2')) 'FULL_CARRIER'
    Assert-True ($q.Status -ceq 'UNKNOWN' -and $null -eq $q.Number -and $null -eq $q.Number2) 'QUERY_AFTER_CLOSE_UNKNOWN'
    Assert-True ($W1XFakeWorld.Violations -ccontains 'QUERY_CLOSED_REF') 'VIOLATION_QUERY_CLOSED_REF'
}

Register-Case 'sanity_fake_configure_unknown_ref_is_unknown' $true {
    $W1XFakeWorld = New-FakeWorld
    $stranger = New-Object object
    $r = Invoke-FakePort 'ConfigureJob' @($stranger)
    Assert-True (Test-ExactCarrier $r ([hashtable]) @('Status', 'Ref', 'Number', 'Number2')) 'FULL_CARRIER'
    Assert-True ($r.Status -ceq 'UNKNOWN') 'NEVER_ACQUIRED_UNKNOWN'
    Assert-True ($W1XFakeWorld.Violations -ccontains 'REF_UNKNOWN') 'VIOLATION_REF_UNKNOWN'
}

# ---------------------------------------------------------------- HT-R3 lot A2 regressions
# New sanities only, over the existing Invoke-FakePort/Add-Script fakes with synthetic objects.
# Acquisition knowledge must come only from a full valid carrier, and a valid SCRIPTED
# acquisition must be as consultable as the default one. Expected to FAIL until lot B2.

Register-Case 'sanity_fake_malformed_acquisition_not_known' $true {
    $W1XFakeWorld = New-FakeWorld
    $ref = New-Object object
    $raw = @{ Status = 'OK'; Ref = $ref; Number = $null; Number2 = $null; Extra = 1 }
    Add-Script $W1XFakeWorld 'CreateJob' $raw
    $r = Invoke-FakePort 'CreateJob' @()
    Assert-True (Test-Same $r $raw) 'RAW_SAME_OBJECT'
    Assert-True ($raw.Count -eq 5 -and $raw.Status -ceq 'OK' -and (Test-Same $raw.Ref $ref) -and $raw.Extra -eq 1) 'RAW_INTACT'
    Assert-True ($W1XFakeWorld.Known.Count -eq 0) 'MALFORMED_NOT_KNOWN'
}

Register-Case 'sanity_fake_scripted_acquisition_is_consultable' $true {
    $W1XFakeWorld = New-FakeWorld
    $ref = New-Object object
    $raw = New-FakeResult 'OK' $ref
    Add-Script $W1XFakeWorld 'CreateJob' $raw
    $r = Invoke-FakePort 'CreateJob' @()
    Assert-True (Test-Same $r $raw) 'RAW_SAME_OBJECT'
    Assert-True ($W1XFakeWorld.Known.Count -eq 1 -and (Test-Same $W1XFakeWorld.Known[0].Ref $ref) -and
        $W1XFakeWorld.Known[0].Role -ceq 'F' -and -not $W1XFakeWorld.Known[0].Closed) 'KNOWN_SAME_REF_ROLE_F'
    $q = Invoke-FakePort 'QueryCounts' @($ref)
    Assert-True (Test-ExactCarrier $q ([hashtable]) @('Status', 'Ref', 'Number', 'Number2')) 'FULL_CARRIER'
    Assert-True ($q.Status -ceq 'OK' -and (Test-ExactType $q.Number ([int])) -and $q.Number -eq 0 -and
        (Test-ExactType $q.Number2 ([int])) -and $q.Number2 -eq 0) 'QUERY_SAME_REF_OK_0_0'
    Assert-True ($W1XFakeWorld.Violations.Count -eq 0) ('FAKE_VIOLATIONS ' + ($W1XFakeWorld.Violations -join ','))
    Assert-True (Test-Same $W1XFakeWorld.Refs['F'] $ref) 'REFS_F_SYNCHRONIZED'
}

# ---------------------------------------------------------------- HT-R5 lot B2 acquisition sanities
# Invalid scripted CreateJob carriers: the raw comes back as the same object and nothing becomes
# known or reaches the F slot. 'ARRAY' is the existing scripted array form (not a single raw).

$InvalidAcquisitions = [ordered]@{
    'missing_key'      = @{ Status = 'OK'; Ref = (New-Object object); Number = $null }
    'extra_key'        = @{ Status = 'OK'; Ref = (New-Object object); Number = $null; Number2 = $null; X = 1 }
    'status_case'      = @{ Status = 'ok'; Ref = (New-Object object); Number = $null; Number2 = $null }
    'status_not_string' = @{ Status = [string[]]@('OK'); Ref = (New-Object object); Number = $null; Number2 = $null }
    'null_ref'         = @{ Status = 'OK'; Ref = $null; Number = $null; Number2 = $null }
    'number_set'       = @{ Status = 'OK'; Ref = (New-Object object); Number = [int]0; Number2 = $null }
    'number2_set'      = @{ Status = 'OK'; Ref = (New-Object object); Number = $null; Number2 = [int]0 }
    'unknown_status'   = @{ Status = 'UNKNOWN'; Ref = (New-Object object); Number = $null; Number2 = $null }
    'control'          = (New-FakeControl)
    'ordered'          = [ordered]@{ Status = 'OK'; Ref = (New-Object object); Number = $null; Number2 = $null }
    'array'            = 'ARRAY'
}
foreach ($ian in $InvalidAcquisitions.Keys) {
    $iaItem = $InvalidAcquisitions[$ian]
    Register-Case ('sanity_fake_invalid_acquisition_not_known_' + $ian) $true {
        $W1XFakeWorld = New-FakeWorld
        Add-Script $W1XFakeWorld 'CreateJob' $iaItem
        $r = Invoke-FakePort 'CreateJob' @()
        if (-not ($iaItem -is [string])) { Assert-True (Test-Same $r $iaItem) 'RAW_SAME_OBJECT' }
        Assert-True ($W1XFakeWorld.Known.Count -eq 0) 'INVALID_NOT_KNOWN'
        Assert-True ($null -eq $W1XFakeWorld.Refs['F']) 'F_SLOT_EMPTY'
    }
}

# Valid scripted acquisition per role: same raw, same Ref with its role in Known, synchronized
# slot. Prerequisite references come from DEFAULT acquisitions through the same path.
$ScriptedAcquisitions = [ordered]@{
    'ASSET' = @('OpenAsset', 'Assets', 'BASE')
    'F'     = @('CreateJob', 'Refs', 'F')
    'Q'     = @('DeriveQ', 'Refs', 'Q')
    'PS'    = @('NewProcess', 'Refs', 'PS')
    'IN'    = @('CaptureIn', 'Refs', 'In')
    'OUT'   = @('CaptureOut', 'Refs', 'Out')
    'ERR'   = @('CaptureErr', 'Refs', 'Err')
}
foreach ($sar in $ScriptedAcquisitions.Keys) {
    $saPort = $ScriptedAcquisitions[$sar][0]
    $saTable = $ScriptedAcquisitions[$sar][1]
    $saKey = $ScriptedAcquisitions[$sar][2]
    Register-Case ('sanity_fake_scripted_acquisition_role_' + $sar) $true {
        $W1XFakeWorld = New-FakeWorld
        $callArgs = @()
        if ($saPort -ceq 'OpenAsset') { $callArgs = @($saKey) }
        if ($saPort -ceq 'DeriveQ') {
            $pre = Invoke-FakePort 'CreateJob' @()
            $callArgs = @($pre.Ref)
        }
        if (@('CaptureIn', 'CaptureOut', 'CaptureErr') -ccontains $saPort) {
            $pre = Invoke-FakePort 'NewProcess' @()
            $callArgs = @($pre.Ref)
        }
        $ref = New-Object object
        $raw = New-FakeResult 'OK' $ref
        Add-Script $W1XFakeWorld $saPort $raw
        $r = Invoke-FakePort $saPort $callArgs
        Assert-True (Test-Same $r $raw) 'RAW_SAME_OBJECT'
        Assert-True ((Test-ExactCarrier $raw ([hashtable]) @('Status', 'Ref', 'Number', 'Number2')) -and
            $raw.Status -ceq 'OK' -and (Test-Same $raw.Ref $ref) -and $null -eq $raw.Number -and $null -eq $raw.Number2) 'RAW_INTACT'
        $k = @($W1XFakeWorld.Known | Where-Object { Test-Same $_.Ref $ref })
        Assert-True ($k.Count -eq 1 -and $k[0].Role -ceq $sar -and -not $k[0].Closed) 'KNOWN_SAME_REF_ROLE'
        Assert-True (Test-Same $W1XFakeWorld[$saTable][$saKey] $ref) 'SLOT_SYNCHRONIZED'
        if ($sar -ceq 'Q') {
            $q = Invoke-FakePort 'QueryCounts' @($ref)
            Assert-True ($q.Status -ceq 'OK' -and $q.Number -eq 0 -and $q.Number2 -eq 0) 'Q_CONSULTABLE_0_0'
        }
        Assert-True ($W1XFakeWorld.Violations.Count -eq 0) ('FAKE_VIOLATIONS ' + ($W1XFakeWorld.Violations -join ','))
    }
}

# ---------------------------------------------------------------- HT-R6 lot B3 source domains
# Synthetic scripted raws only (no handle/argv). Post-exit tuples: the first TWO reads of the
# port stay DEFAULT (pre tuple by F, informative run tuple by Q, as flow_post_invalid_tuple_retains);
# the SAME bad raw then fills the queue well beyond the decision budget, so no default recovery.
# Values that a coercion would turn into a releasable (1,0,0) are preferred ($true, $false, long).

$PostCountForms = [ordered]@{
    'flow_post_counts_total_bool'        = @($true, [int]0)
    'flow_post_counts_total_long'        = @([long]1, [int]0)
    'flow_post_counts_total_negative'    = @([int]-1, [int]0)
    'flow_post_counts_total_over_two'    = @([int]3, [int]0)
    'flow_post_counts_active_bool'       = @([int]1, $false)
    'flow_post_counts_active_long'       = @([int]1, [long]0)
    'flow_post_counts_active_negative'   = @([int]1, [int]-1)
    'flow_post_counts_active_over_two'   = @([int]2, [int]3)
    'flow_post_counts_active_over_total' = @([int]1, [int]2)
}
$PostMemberForms = [ordered]@{
    'flow_post_members_bool'             = $false
    'flow_post_members_long'             = [long]0
    'flow_post_members_negative'         = [int]-1
    'flow_post_members_over_two'         = [int]3
    'flow_post_members_differs_active'   = [int]1
}
$PostTupleCases = [ordered]@{}
foreach ($pn in $PostCountForms.Keys) {
    $PostTupleCases[$pn] = @('QueryCounts', (New-FakeResult 'OK' $null $PostCountForms[$pn][0] $PostCountForms[$pn][1]))
}
foreach ($pn in $PostMemberForms.Keys) {
    # Counts stay DEFAULT post-exit (total 1, active 0); only members is bad.
    $PostTupleCases[$pn] = @('QueryMembers', (New-FakeResult 'OK' $null $PostMemberForms[$pn]))
}
foreach ($ptn in $PostTupleCases.Keys) {
    $ptPort = $PostTupleCases[$ptn][0]
    $ptRaw = $PostTupleCases[$ptn][1]
    Add-FlowCase $ptn {
        param($w)
        for ($i = 0; $i -lt 2; $i++) { Add-Script $w $ptPort 'DEFAULT' }
        for ($i = 0; $i -lt 200; $i++) { Add-Script $w $ptPort $ptRaw }
    } {
        param($w, $c, $o)
        Assert-True ($o -ceq 'RETAIN') 'RETAIN'
        $hit = -1
        for ($i = 0; $i -lt $w.Log.Count; $i++) {
            if ($w.Log[$i].Name -ceq $ptPort -and (Test-Same $w.Log[$i].Result $ptRaw)) { $hit = $i; break }
        }
        Assert-True ($hit -ge 0) 'BAD_TUPLE_OBSERVED'
        $prior = @($w.Log | Select-Object -First $hit | Where-Object { $_.Name -ceq $ptPort })
        Assert-True ($prior.Count -eq 2) 'TWO_DEFAULT_READS_BEFORE'
        $exited = -1
        for ($i = 0; $i -lt $hit; $i++) {
            $e = $w.Log[$i]
            if ($e.Name -ceq 'WaitExit' -and $e.Result -is [hashtable] -and $e.Result.Status -ceq 'EXITED') { $exited = $i }
        }
        Assert-True ($exited -ge 0) 'BAD_TUPLE_AFTER_POSITIVE_EXIT'
        Assert-True (Test-Same $w.Log[$hit].Args[0] $w.Refs['Q']) 'BAD_TUPLE_BY_Q'
        Assert-NotCalled $w @('DisposeS', 'CloseAsset', 'EmitRecord')
        Assert-True ((Get-Calls $w 'CloseRef').Count -eq 1) 'Q_NOT_CLOSED'
        foreach ($pk in @('PostTotal', 'PostActive', 'PostMembers')) {
            Assert-True ($null -eq $c[$pk]) ('NO_COERCED_' + $pk)
        }
    }
}

# DeriveC raw OK with a Number outside [UInt64] 1..2^64-2 or of the wrong type: invalid form,
# recovered like the existing UNKNOWN path (one CloseIn after positive streams, no write).
# Later cleanup/emission is NOT banned here; it follows the later facts as in flow_derivec_unknown.
$DeriveCForms = [ordered]@{
    'flow_derivec_uint64_zero'  = [UInt64]0
    'flow_derivec_uint64_max'   = [UInt64]::MaxValue
    'flow_derivec_type_int'     = [int]12345
    'flow_derivec_type_long'    = [long]12345
    'flow_derivec_type_bool'    = $true
    'flow_derivec_type_string'  = '12345'
}
foreach ($dcn in $DeriveCForms.Keys) {
    $dcRaw = New-FakeResult 'OK' $null $DeriveCForms[$dcn]
    Add-FlowCase $dcn { param($w) Add-Script $w 'DeriveC' $dcRaw } {
        param($w, $c, $o)
        $di = Get-Index $w 'DeriveC'
        Assert-True ($di -ge 0 -and (Test-Same $w.Log[$di].Result $dcRaw)) 'BAD_DERIVEC_OBSERVED'
        Assert-Record (Get-OneRecord $w) @{ status = 'UNKNOWN'; error = 'INTERNAL'; xfer = 'UNKNOWN'; ack = 'NONE' }
        Assert-NotCalled $w @('WriteIn', 'FlushIn')
        Assert-True ($w.Written.Count -eq 0) 'NOTHING_WRITTEN'
        Assert-True ((Get-Calls $w 'CloseIn').Count -eq 1) 'ONE_CLOSEIN'
        Assert-True ((Get-Index $w 'CloseIn') -gt (Get-Index $w 'CaptureErr')) 'CLOSEIN_AFTER_STREAMS'
        Assert-True ($null -eq $c.CValue) 'NO_INVALID_CVALUE'
    }
}

# ExitCode raw OK with a Number that is not [int] (or absent) after a positive exit: RETAIN,
# no Q close/dispose/assets/record and no invented exit code. The [int] nonzero case exists.
$ExitCodeForms = [ordered]@{
    'flow_exitcode_number_bool'   = $false
    'flow_exitcode_number_long'   = [long]0
    'flow_exitcode_number_string' = '0'
    'flow_exitcode_number_null'   = $null
}
foreach ($ecn in $ExitCodeForms.Keys) {
    $ecRaw = New-FakeResult 'OK' $null $ExitCodeForms[$ecn]
    Add-FlowCase $ecn { param($w) Add-Script $w 'ExitCode' $ecRaw } {
        param($w, $c, $o)
        Assert-True ($o -ceq 'RETAIN') 'RETAIN'
        $xi = Get-Index $w 'ExitCode'
        Assert-True ($xi -ge 0 -and (Test-Same $w.Log[$xi].Result $ecRaw)) 'BAD_EXITCODE_OBSERVED'
        Assert-True ((Get-Calls $w 'ExitCode').Count -eq 1) 'ONE_EXITCODE'
        $exited = -1
        for ($i = 0; $i -lt $xi; $i++) {
            $e = $w.Log[$i]
            if ($e.Name -ceq 'WaitExit' -and $e.Result -is [hashtable] -and $e.Result.Status -ceq 'EXITED') { $exited = $i }
        }
        Assert-True ($exited -ge 0) 'EXITCODE_AFTER_POSITIVE_EXIT'
        Assert-NotCalled $w @('DisposeS', 'CloseAsset', 'EmitRecord')
        Assert-True ((Get-Calls $w 'CloseRef').Count -eq 1) 'Q_NOT_CLOSED'
        Assert-True ($null -eq $c.ExitCode) 'NO_INVENTED_EXITCODE'
    }
}

# ---------------------------------------------------------------- HT-R8 emission-contract regressions
# Motivated reopening (SR1/HT-R8): ControlPhases delivers CONTROL through the EmitRecord call
# itself, while Assert-Common forbids ANY EmitRecord call on RETAIN. Intended contract for
# Assert-Common: RETAIN is accepted with NO emission attempt, or with EXACTLY ONE EmitRecord
# attempt whose logged result is the exact four-key CONTROL carrier whose Ref is the SAME object
# as FirstControl, with no effect port after it and no fake-confirmed emission. Everything else
# that attempted an emission and still RETAINs is rejected. These sanities use synthetic fake
# worlds only (no real engine stop); the positive control case is expected RED until the
# narrow Assert-Common repair. A negative passes ONLY on the expected assertion rejection.

$EmitRejection = 'ASSERT RETAIN_WITHOUT_EMISSION'
$EmitCardinality = 'ASSERT CARDINALITY EmitRecord'

function Get-W1XAssertCommonRejection($World, $Res) {
    # Runs the existing Assert-Common unchanged; returns $null when accepted, else the message.
    try {
        Assert-Common $World $Res
    } catch {
        return [string]$_.Exception.Message
    }
    return $null
}

function New-W1XEmitWorld([object[]]$Entries) {
    # Synthetic log: one OpenAsset effect, then the given entries, in order.
    $w = New-FakeWorld
    $w.Log.Add(@{ Name = 'OpenAsset'; Args = @('BASE'); Result = (New-FakeResult 'OK' (New-Object object)) })
    foreach ($e in $Entries) { $w.Log.Add($e) }
    return $w
}

Register-Case 'sanity_emit_contract_accepts_retain_without_attempt' $true {
    $w = New-W1XEmitWorld @()
    $res = @{ O = 'RETAIN'; C = @{ FirstControl = $null } }
    $m = Get-W1XAssertCommonRejection $w $res
    Assert-True ($null -eq $m) ('RETAIN_NO_ATTEMPT_REJECTED ' + $m)
}

Register-Case 'sanity_emit_contract_accepts_retain_with_one_control_attempt' $true {
    $ctl = New-FakeControl
    $w = New-W1XEmitWorld @(@{ Name = 'EmitRecord'; Args = @('line'); Result = $ctl })
    $res = @{ O = 'RETAIN'; C = @{ FirstControl = $ctl.Ref } }
    $m = Get-W1XAssertCommonRejection $w $res
    Assert-True ($null -eq $m) ('RETAIN_CONTROL_ATTEMPT_REJECTED ' + $m)
}

$EmitNegativeCtl = New-FakeControl
$EmitNegativeObj = New-Object object
$EmitNegatives = [ordered]@{
    'ok_then_retain'         = @(@(@{ Name = 'EmitRecord'; Args = @('line'); Result = (New-FakeResult 'OK') }), $null, $false)
    'raised_then_retain'     = @(@(@{ Name = 'EmitRecord'; Args = @('line'); Result = (New-FakeResult 'RAISED') }), $null, $false)
    'fault_then_retain'      = @(@(@{ Name = 'EmitRecord'; Args = @('line'); Result = 'THROW' }), $null, $false)
    'control_wrong_identity' = @(@(@{ Name = 'EmitRecord'; Args = @('line'); Result = $EmitNegativeCtl }), (New-Object object), $false)
    'control_missing_key'    = @(@(@{ Name = 'EmitRecord'; Args = @('line'); Result = @{ Status = 'CONTROL'; Ref = $EmitNegativeObj; Number = $null } }), $EmitNegativeObj, $false)
    'control_number_set'     = @(@(@{ Name = 'EmitRecord'; Args = @('line'); Result = @{ Status = 'CONTROL'; Ref = $EmitNegativeObj; Number = [int]1; Number2 = $null } }), $EmitNegativeObj, $false)
    'control_null_ref'       = @(@(@{ Name = 'EmitRecord'; Args = @('line'); Result = @{ Status = 'CONTROL'; Ref = $null; Number = $null; Number2 = $null } }), $null, $false)
    'second_attempt'         = @(@(@{ Name = 'EmitRecord'; Args = @('line'); Result = $EmitNegativeCtl }, @{ Name = 'EmitRecord'; Args = @('line'); Result = $EmitNegativeCtl }), $EmitNegativeCtl.Ref, $false)
    'effect_after_control'   = @(@(@{ Name = 'EmitRecord'; Args = @('line'); Result = $EmitNegativeCtl }, @{ Name = 'CloseAsset'; Args = @($EmitNegativeObj); Result = (New-FakeResult 'CLOSED') }), $EmitNegativeCtl.Ref, $false)
    'control_but_confirmed'  = @(@(@{ Name = 'EmitRecord'; Args = @('line'); Result = $EmitNegativeCtl }), $EmitNegativeCtl.Ref, $true)
}
foreach ($en in $EmitNegatives.Keys) {
    $enEntries = $EmitNegatives[$en][0]
    $enFirst = $EmitNegatives[$en][1]
    $enConfirmed = $EmitNegatives[$en][2]
    Register-Case ('sanity_emit_contract_rejects_' + $en) $true {
        $w = New-W1XEmitWorld $enEntries
        if ($enConfirmed) { $w.Emitted.Add('line') }
        $res = @{ O = 'RETAIN'; C = @{ FirstControl = $enFirst } }
        $m = Get-W1XAssertCommonRejection $w $res
        Assert-True ($null -ne $m) 'NOT_REJECTED'
        $expected = $m.StartsWith($EmitRejection)
        if ($en -ceq 'second_attempt') { $expected = $expected -or ($m -ceq $EmitCardinality) }
        Assert-True $expected ('UNEXPECTED_REJECTION ' + $m)
    }
}

Register-Case 'flow_probe_control_at_emitrecord_facts' $false {
    # Real-source logic with fake ports, independent from Assert-Common: separates the attempted
    # EmitRecord call (which delivers CONTROL) from a fake-confirmed emission. No physical claim.
    Require-Source
    $world = New-FakeWorld
    $ctl = New-FakeControl
    Add-Script $world 'EmitRecord' $ctl
    $res = Invoke-HostFlow $world $FakeApp $FakeDir
    Assert-True ($res.O -ceq 'RETAIN') 'PROBE_RETAIN'
    $emits = Get-Calls $world 'EmitRecord'
    Assert-True ($emits.Count -eq 1) 'PROBE_ONE_EMIT_ATTEMPT'
    Assert-True (Test-Same $emits[0].Result $ctl) 'PROBE_ATTEMPT_RESULT_IS_CONTROL'
    Assert-True (Test-ExactCarrier $emits[0].Result ([hashtable]) @('Status', 'Ref', 'Number', 'Number2')) 'PROBE_CONTROL_CARRIER'
    Assert-True (Test-Same $res.C.FirstControl $ctl.Ref) 'PROBE_FIRST_CONTROL_IDENTITY'
    Assert-True ($res.C.FirstError -ceq 'CONTROL') 'PROBE_CONTROL_CATEGORY'
    Assert-True ((Get-Index $world 'EmitRecord') -eq ($world.Log.Count - 1)) 'PROBE_NO_LATER_PORT'
    Assert-True ($world.Emitted.Count -eq 0) 'PROBE_NO_CONFIRMED_EMISSION'
    Assert-True ($world.Violations.Count -eq 0) ('PROBE_FAKE_VIOLATIONS ' + ($world.Violations -join ','))
}

# ---------------------------------------------------------------- HT-R9 raw Status type regressions
# Exact outer four-key carrier, same opaque Ref as FirstControl, null numbers, one EmitRecord,
# no later effect, no confirmed emission; ONLY the raw Status type is wrong (bool / array).
# Built literally: New-FakeResult would coerce Status to string. Expected RED until the exact
# string guard on Status is added to Assert-Common.

$EmitStatusTypeForms = [ordered]@{
    'control_status_bool'  = $true
    'control_status_array' = @('CONTROL')
}
foreach ($stn in $EmitStatusTypeForms.Keys) {
    $stStatus = $EmitStatusTypeForms[$stn]
    Register-Case ('sanity_emit_contract_rejects_' + $stn) $true {
        $ref = New-Object object
        $carrier = @{ Status = $stStatus; Ref = $ref; Number = $null; Number2 = $null }
        Assert-True (Test-ExactCarrier $carrier ([hashtable]) @('Status', 'Ref', 'Number', 'Number2')) 'FIXTURE_OUTER_CARRIER'
        Assert-True (-not (Test-ExactType $carrier.Status ([string]))) 'FIXTURE_STATUS_NOT_STRING'
        $w = New-W1XEmitWorld @(@{ Name = 'EmitRecord'; Args = @('line'); Result = $carrier })
        $res = @{ O = 'RETAIN'; C = @{ FirstControl = $ref } }
        $m = Get-W1XAssertCommonRejection $w $res
        Assert-True ($null -ne $m) 'NOT_REJECTED'
        Assert-True ($m.StartsWith($EmitRejection)) ('UNEXPECTED_REJECTION ' + $m)
    }
}

# ---------------------------------------------------------------- summary

$total = $Results.Count
$failed = @($Results | Where-Object { -not $_.Ok }).Count
$passed = $total - $failed
$sanityPass = @($Results | Where-Object { $_.Sanity -and $_.Ok }).Count
[Console]::Out.WriteLine("W1XH_FAKE TOTAL=$total SANITY_PASS=$sanityPass PASS=$passed FAIL=$failed")
if ($failed -eq 0) { exit 0 }
exit 1
