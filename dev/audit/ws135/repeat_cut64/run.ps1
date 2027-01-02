param(
    [Parameter(Mandatory)] [string] $Dependencies,
    [Parameter(Mandatory)] [ValidateSet('topics', 'capture', 'proof', 'replay')] [string[]] $Steps
)

$env:TMPDIR = $env:TEMP = $env:TMP = 'E:/ledgr-tmp/ws135-repeat'
$env:R_LIBS_USER = $Dependencies
$env:LEDGR_INTERNAL_DEBUG = '1'
foreach ($locale in 'LANG', 'LC_ALL', 'LC_CTYPE') {
    Remove-Item -LiteralPath "Env:$locale" -ErrorAction SilentlyContinue
}
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$rscript = 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe'
$out = (Resolve-Path -LiteralPath 'dev/audit/ws135/repeat_cut64').Path.Replace('\', '/')
$candidate = 'E:/ledgr-tmp/q11/libC'
$original = 'E:/ledgr-tmp/ws135'

function Invoke-EvidenceR($script, $log, [string[]]$scriptArgs) {
    $lines = @(& $rscript --vanilla "$out/$script.R" @scriptArgs 2>&1 | ForEach-Object {
        "$_" -replace '(?i)[A-Z]:[/\\]Users[/\\][^/\\\s]+[/\\]', '<home>/'
    })
    $status = $LASTEXITCODE
    [IO.File]::WriteAllLines("$out/$log.log", [string[]]$lines, [Text.UTF8Encoding]::new($false))
    $lines | Write-Output
    if ($status -ne 0) { throw "$script exited with status $status" }
}

foreach ($step in $Steps) {
    switch ($step) {
        'topics' { Invoke-EvidenceR topics topics @($candidate) }
        'capture' { Invoke-EvidenceR capture capture @($candidate, "$out/output",
            "$original/capture-ws135.R", "$original/reason-review/capture.R") }
        'proof' { Invoke-EvidenceR proof proof @($candidate) }
        'replay' {
            $work = "$env:TMPDIR/replay-$([guid]::NewGuid().ToString('N').Substring(0, 8))"
            foreach ($role in 'candidate', 'base') {
                $lib = if ($role -eq 'candidate') { $candidate } else { "$original/base-lib" }
                $store = "$work/$role"
                Invoke-EvidenceR replay "replay-$role-make" @($lib, $role, 'make', $store, $out)
                Invoke-EvidenceR replay "replay-$role-read" @($lib, $role, 'read', $store, $out,
                    "$original/reason-review/nottr-deps")
            }
        }
    }
}
