param([switch]$Check)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$claude = Join-Path $env:USERPROFILE '.claude'
$dsh = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE '.dsh' }
$trash = Join-Path $dsh '_待删除'

# CLAUDE.md → AGENTS.md 时要替换的 Claude 专有说法
$Replacements = @(
    @("回答只给用户要的东西：不加免责声明、不过度解释、不附没问的内容。`n", ''),
    @('派给 subagent（Opus，用 Agent 工具）或 Codex 执行', '派给 subagent 或 Codex 执行')
)

# 1. AGENTS.md
$src = [IO.File]::ReadAllText((Join-Path $claude 'CLAUDE.md'), [Text.Encoding]::UTF8) -replace "`r`n", "`n"
foreach ($r in $Replacements) {
    if (-not $src.Contains($r[0])) { Write-Output "警告：CLAUDE.md 里找不到要替换的文字：$($r[0])" }
    $src = $src.Replace($r[0], $r[1])
}
$dst = Join-Path $dsh 'AGENTS.md'
$old = if (Test-Path $dst) { [IO.File]::ReadAllText($dst, [Text.Encoding]::UTF8) } else { $null }
if ($old -eq $src) {
    Write-Output 'AGENTS.md：已是最新'
} elseif ($Check) {
    Write-Output 'AGENTS.md：需要更新'
} else {
    if ($null -ne $old) {
        New-Item -ItemType Directory -Force $trash | Out-Null
        Copy-Item $dst (Join-Path $trash ('AGENTS.md.' + (Get-Date -Format 'yyyyMMdd-HHmmss')))
    }
    [IO.File]::WriteAllText($dst, $src, (New-Object Text.UTF8Encoding $false))
    Write-Output 'AGENTS.md：已更新'
}

# 2. skills：只同步 ~/.claude/skills 下的 Junction
$dshSkills = Join-Path $dsh 'skills'
if (-not $Check) { New-Item -ItemType Directory -Force $dshSkills | Out-Null }
$links = Get-ChildItem (Join-Path $claude 'skills') -Directory | Where-Object { $_.LinkType -eq 'Junction' -and $_.Name -ne 'dsh-config-sync' }
foreach ($l in $links) {
    $target = @($l.Target)[0]
    $p = Join-Path $dshSkills $l.Name
    if (Test-Path $p) {
        $cur = Get-Item $p
        if ($cur.LinkType -ne 'Junction' -or @($cur.Target)[0] -ne $target) { Write-Output "skill $($l.Name)：已存在但不是指向 $target 的 Junction，未处理" }
        else { Write-Output "skill $($l.Name)：已登记" }
    } elseif ($Check) {
        Write-Output "skill $($l.Name)：缺少"
    } else {
        New-Item -ItemType Junction -Path $p -Target $target | Out-Null
        Write-Output "skill $($l.Name)：已新增"
    }
}
if (Test-Path $dshSkills) {
    $names = $links.Name
    Get-ChildItem $dshSkills -Directory | Where-Object { $_.LinkType -eq 'Junction' -and $names -notcontains $_.Name } |
        ForEach-Object { Write-Output "skill $($_.Name)：Claude 侧已没有登记（未处理）" }
}
