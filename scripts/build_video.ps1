<#
.SYNOPSIS
  本地 ffmpeg 合成竖屏配音字幕视频（1080x1920, H.264 + AAC）。

.DESCRIPTION
  读取 JSON 配置：背景图、分段配音（段间插静音）、逐句两行字幕、标题、话题标签，
  生成 narration.wav 与 filter_complex 滤镜脚本，调用便携 ffmpeg 合成成片。

.PARAMETER WorkDir
  素材目录（背景图、分段 wav、配置 json 所在目录）。

.PARAMETER ConfigPath
  配置 json 路径（默认 WorkDir\video_config.json）。

.PARAMETER FfmpegDir
  含 ffmpeg.exe / ffprobe.exe 的目录（便携版）。

.EXAMPLE
  pwsh -File build_video.ps1 -WorkDir .\publish2 -FfmpegDir .\bin
#>

param(
  [Parameter(Mandatory = $true)][string]$WorkDir,
  [string]$ConfigPath,
  [string]$FfmpegDir
)

$ErrorActionPreference = 'Stop'
$WorkDir = (Resolve-Path $WorkDir).Path
if (-not $ConfigPath) { $ConfigPath = Join-Path $WorkDir 'video_config.json' }
$cfg = Get-Content $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json

$ffmpeg = if ($FfmpegDir) { Join-Path $FfmpegDir 'ffmpeg.exe' } else { 'ffmpeg' }
$ffprobe = if ($FfmpegDir) { Join-Path $FfmpegDir 'ffprobe.exe' } else { 'ffprobe' }

$bg = Join-Path $WorkDir $cfg.background
$silence = if ($cfg.silence) { Join-Path $WorkDir $cfg.silence } else { Join-Path $WorkDir 'silence.wav' }
$narration = Join-Path $WorkDir 'narration.wav'
$out = Join-Path $WorkDir $cfg.output

if (-not (Test-Path $bg)) { throw "背景图不存在: $bg" }

# 1. 静音段（缺失则生成 0.25s 44.1kHz 单声道静音）
if (-not (Test-Path $silence)) {
  & $ffmpeg -y -f lavfi -i anullsrc=r=44100:cl=mono -t 0.25 -c:a pcm_s16le $silence | Out-Null
}

# 2. 拼接配音：s1, silence, s2, silence, ...
$concat = Join-Path $WorkDir 'concat.txt'
$lines = @()
for ($i = 0; $i -lt $cfg.audio.Count; $i++) {
  $wav = Join-Path $WorkDir $cfg.audio[$i]
  if (-not (Test-Path $wav)) { throw "配音文件不存在: $wav" }
  $lines += "file '$($cfg.audio[$i])'"
  if ($i -lt $cfg.audio.Count - 1) { $lines += "file '$([IO.Path]::GetFileName($silence))'" }
}
Set-Content -Path $concat -Value $lines -Encoding UTF8
& $ffmpeg -y -f concat -safe 0 -i $concat -c:a pcm_s16le -ar 44100 $narration | Out-Null

# 配音总时长（用于 -t 兜底）
$dur = & $ffprobe -v error -show_entries format=duration -of csv=p=0 $narration
$dur = [double]$dur

# 3. 生成 filter_complex
function Escape-Drawtext([string]$s) {
  if ($null -eq $s) { return '' }
  $s = $s -replace '\\', '/'
  $s = $s -replace ':', '\:'
  $s = $s -replace "'", "\'"
  $s = $s -replace '&', '\&'
  return $s
}

$fontB = 'C\:/Windows/Fonts/msyhbd.ttc'
$fontR = 'C\:/Windows/Fonts/msyh.ttc'
$filter = @()
$filter += "[0:v]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,zoompan=z='min(zoom+0.0004,1.05)':d=1:x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':s=1080x1920:fps=30[bg];"

$prev = 'bg'
$titleEsc = Escape-Drawtext $cfg.title
$filter += "[bg]drawtext=fontfile='${fontB}':text='${titleEsc}':fontcolor=white:fontsize=38:borderw=2:bordercolor=black:box=1:boxcolor=black@0.4:boxborderw=14:x=(w-text_w)/2:y=140[t];"
$prev = 't'

$segIdx = 0
foreach ($seg in $cfg.segments) {
  $segIdx++
  $en = "between(t,$($seg.start),$($seg.end))"
  $l1 = Escape-Drawtext $seg.line1
  $l2 = Escape-Drawtext $seg.line2
  $size1 = if ($seg.line1.Length -gt 14) { 42 } else { 46 }
  $size2 = if ($seg.line2.Length -gt 14) { 42 } else { 46 }
  $a = "v${segIdx}a"
  $b = "v${segIdx}"
  $filter += "[$prev]drawtext=fontfile='${fontB}':text='${l1}':fontcolor=white:fontsize=${size1}:borderw=3:bordercolor=black:shadowcolor=black@0.6:shadowx=2:shadowy=2:x=(w-text_w)/2:y=h-600:enable='${en}'[$a];"
  $filter += "[$a]drawtext=fontfile='${fontB}':text='${l2}':fontcolor=white:fontsize=${size2}:borderw=3:bordercolor=black:shadowcolor=black@0.6:shadowx=2:shadowy=2:x=(w-text_w)/2:y=h-520:enable='${en}'[$b];"
  $prev = $b
}

$tagsEsc = Escape-Drawtext $cfg.tags
$filter += "[$prev]drawtext=fontfile='${fontR}':text='${tagsEsc}':fontcolor=white@0.85:fontsize=30:borderw=1:bordercolor=black:x=(w-text_w)/2:y=h-110[v]"

$filterPath = Join-Path $WorkDir 'filter.txt'
Set-Content -Path $filterPath -Value ($filter -join "`n") -Encoding UTF8

# 4. 合成成片
& $ffmpeg -y -loop 1 -i $bg -i $narration -filter_complex_script $filterPath `
  -map '[v]' -map 1:a -t $dur `
  -c:v libx264 -profile:v high -crf 20 -pix_fmt yuv420p -r 30 `
  -c:a aac -ar 44100 -b:a 128k -shortest $out

if (-not (Test-Path $out)) { throw '成片生成失败' }
$info = Get-Item $out
Write-Output ("OK: {0} ({1:N0} bytes, {2:N1}s)" -f $info.FullName, $info.Length, $dur)
