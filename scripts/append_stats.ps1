<#
.SYNOPSIS
  追加一轮作品指标到追踪 CSV，并与上一轮同作品对比输出变化。

.DESCRIPTION
  表头固定 time,work,play,like,comment,share；文件不存在时自动写表头。
  写入前读取上一轮同作品（《》内核心标题匹配）的基线，输出涨跌对比。

.PARAMETER CsvPath
  CSV 文件路径。

.PARAMETER Work
  作品名（含发布时间/时长/状态标注）。

.PARAMETER Play / Like / Comment / Share
  四项指标；无指标（审核中/私密/未找到）传 '-'。

.PARAMETER Time
  采集时间，默认本地时间 'yyyy-MM-dd HH:mm'。

.EXAMPLE
  pwsh -File append_stats.ps1 -CsvPath .\douyin_stats.csv -Work "02:05改进版(00:36)《...》" -Play 12 -Like 0 -Comment 1 -Share 0
#>

param(
  [Parameter(Mandatory = $true)][string]$CsvPath,
  [Parameter(Mandatory = $true)][string]$Work,
  [string]$Play = '-',
  [string]$Like = '-',
  [string]$Comment = '-',
  [string]$Share = '-',
  [string]$Time
)

$ErrorActionPreference = 'Stop'
$header = 'time,work,play,like,comment,share'

if (-not (Test-Path $CsvPath)) {
  Set-Content -Path $CsvPath -Value $header -Encoding UTF8
}

# 读取上一轮同作品基线：取最近一条核心标题（《》内文字，或去标注后的 work）相同的记录
$core = if ($Work -match '《([^》]+)》') { $Matches[1] } else { ($Work -replace '【[^】]*】', '').Trim() }
$prevLine = Get-Content $CsvPath -Encoding UTF8 |
  Where-Object { $_ -and $_ -notmatch '^time,' -and $_.Contains($core) } |
  Select-Object -Last 1

$basePlay = '-'; $baseLike = '-'; $baseComment = '-'; $baseShare = '-'
if ($prevLine) {
  $p = $prevLine -split ',', 6
  if ($p.Count -ge 5) { $basePlay = $p[2]; $baseLike = $p[3]; $baseComment = $p[4]; $baseShare = $p[5] }
}

if (-not $Time) { $Time = Get-Date -Format 'yyyy-MM-dd HH:mm' }

# work 含逗号则双引号包裹
$workField = if ($Work -match ',') { '"' + ($Work -replace '"', '""') + '"' } else { $Work }
$row = "$Time,$workField,$Play,$Like,$Comment,$Share"
Add-Content -Path $CsvPath -Value $row -Encoding UTF8

# 内联对比：仅当新旧两端都是整数时才计算涨跌，结果用纯字符串拼接，避免管道对象展开
function To-IntOrNull([string]$v) {
  if ($v -eq '-' -or $null -eq $v) { return $null }
  $n = 0
  if ([int]::TryParse($v, [ref]$n)) { return $n }
  return $null
}

$metrics = @(
  @{ name = 'play';    cur = $Play;    old = $basePlay },
  @{ name = 'like';    cur = $Like;    old = $baseLike },
  @{ name = 'comment'; cur = $Comment; old = $baseComment },
  @{ name = 'share';   cur = $Share;   old = $baseShare }
)

$changeLines = @()
foreach ($m in $metrics) {
  $c = To-IntOrNull $m.cur
  $o = To-IntOrNull $m.old
  if ($null -eq $c -or $null -eq $o) { continue }
  $delta = $c - $o
  if ($delta -eq 0) { continue }
  $sign = if ($delta -gt 0) { '+' } else { '' }
  $changeLines += ("{0}: {1} -> {2} ({3}{4})" -f $m.name, $o, $c, $sign, $delta)
}

if ($changeLines.Count -eq 0) {
  Write-Output "$Time  $Work  数据未变动"
} else {
  foreach ($line in $changeLines) { Write-Output "$Time  $Work  $line" }
}
