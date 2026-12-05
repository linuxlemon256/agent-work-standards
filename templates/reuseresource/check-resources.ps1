param(
  [string]$Name,
  [int]$Port,
  [string]$Root = (Join-Path $HOME '.reuseresource'),
  [switch]$WriteStamp
)

$ErrorActionPreference = 'Stop'
$verdict = @()

function Get-Field($text, $key) {
  $m = [regex]::Match($text, "(?m)^-\s*$([regex]::Escape($key))\s*:\s*(.+?)\s*$")
  if ($m.Success) { return $m.Groups[1].Value } else { return '' }
}

Write-Output "== 登记表闸门 $Root =="

if (-not (Test-Path $Root)) {
  Write-Output "提示: 登记表目录不存在（$Root），跳过登记表检索，仅检查本机运行状态"
}

$escapedName = if ($Name) { [regex]::Escape($Name) } else { '' }

# 闸0：历史问题与修复
if ($Name) {
  $issueDir = Join-Path $Root 'issues'
  $ihits = @()
  if (Test-Path $issueDir) {
    foreach ($f in Get-ChildItem $issueDir -File -Filter '*.md') {
      $it = [IO.File]::ReadAllText($f.FullName)
      if ($f.Name -like "*$Name*" -or $it -match $escapedName) {
        $istat = Get-Field $it '状态'
        $iprob = Get-Field $it '问题'
        if ($iprob.Length -gt 60) { $iprob = $iprob.Substring(0, 60) + '…' }
        $ihits += "  - $($f.Name) | 状态=$istat`n    问题=$iprob"
      }
    }
  }
  if ($ihits.Count -gt 0) {
    Write-Output "闸0 问题库: 命中 $($ihits.Count) 条，先看修复"
    $ihits | Select-Object -First 5 | ForEach-Object { Write-Output $_ }
    if ($ihits.Count -gt 5) { Write-Output "  ... 另有 $($ihits.Count - 5) 条" }
    $verdict += "问题=命中($($ihits.Count))"
  } else {
    Write-Output "闸0 问题库: 无命中"
    $verdict += '问题=无'
  }
}

# 闸1：依赖 / 图片
if ($Name) {
  $hits = @()
  foreach ($dir in @('python', 'native', 'models', 'services', 'projects', 'images')) {
    $d = Join-Path $Root $dir
    if (-not (Test-Path $d)) { continue }
    foreach ($f in Get-ChildItem $d -Recurse -File -Filter '*.md') {
      if ($f.Name -in @('README.md')) { continue }
      $t = [IO.File]::ReadAllText($f.FullName)
      if ($f.Name -like "*$Name*" -or $t -match "(?im)^-\s*(包名|模型名|组件|服务名)\s*:\s*.*$escapedName") {
        $pkg = Get-Field $t '包名'
        if (-not $pkg) { $pkg = Get-Field $t '模型名' }
        $parts = @()
        if ($pkg) { $parts += "名称=$pkg" }
        foreach ($k in @('版本', '平台标签', '模型类型', '适用架构', '依托底模', '量化位', '大小', '状态')) {
          $v = Get-Field $t $k
          if ($v) { $parts += "$k=$v" }
        }
        $path = Get-Field $t '路径'
        $hits += "  - $($f.Name) | " + ($parts -join ' ') + "`n    路径=$path"
      }
    }
  }
  if ($hits.Count -gt 0) {
    Write-Output "闸1 依赖: 命中 $($hits.Count) 条，必须复用"
    $hits | Select-Object -First 8 | ForEach-Object { Write-Output $_ }
    if ($hits.Count -gt 8) { Write-Output "  ... 另有 $($hits.Count - 8) 条，按关键词再查" }
    $verdict += "依赖=命中($($hits.Count))"
  } else {
    Write-Output "闸1 依赖: 无命中"
    $verdict += '依赖=无'
  }
} else {
  $verdict += '依赖=未查'
}

# 闸2：服务登记
if ($Port -gt 0) {
  $svcDir = Join-Path $Root 'services'
  $svc = @()
  if (Test-Path $svcDir) {
    $svc = Get-ChildItem $svcDir -File -Filter "$Port-*.md"
  }
  if ($svc.Count -gt 0) {
    Write-Output "闸2 服务: 端口 $Port 已有登记 $($svc.Count) 条"
    foreach ($f in $svc) {
      $t = [IO.File]::ReadAllText($f.FullName)
      Write-Output "  - $($f.Name) | 服务名=$(Get-Field $t '服务名') 进程=$(Get-Field $t '进程内服务名') 路径=$(Get-Field $t '服务文件路径')"
    }
    $verdict += "服务=有登记($($svc.Count))"
  } else {
    Write-Output "闸2 服务: 端口 $Port 无登记"
    $verdict += '服务=无'
  }

  # 闸3：实际占用
  $conn = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
  if ($conn) {
    $proc = Get-Process -Id ($conn | Select-Object -First 1 -ExpandProperty OwningProcess) -ErrorAction SilentlyContinue
    Write-Output "闸3 占用: 端口 $Port 已被占用 | PID=$($conn[0].OwningProcess) 进程=$($proc.ProcessName)"
    $verdict += "占用=有($($proc.ProcessName))"
  } else {
    Write-Output "闸3 占用: 端口 $Port 空闲"
    $verdict += '占用=无'
  }
} else {
  $verdict += '端口=未查'
}

Write-Output ("结论: " + ($verdict -join ' / '))
# 默认只读不落盘；仅显式传入 -WriteStamp 且登记表目录存在时写入闸门戳
if ($WriteStamp -and (Test-Path $Root)) {
  $stamp = Join-Path $Root '.gate-stamp'
  try {
    @{ at = (Get-Date).ToString('o'); name = $Name; port = $Port; verdict = ($verdict -join ' / ') } |
      ConvertTo-Json -Compress | Set-Content -LiteralPath $stamp -Encoding UTF8
  } catch { }
}
