@echo off
setlocal DisableDelayedExpansion
set "FOX_CMD=%~f0"
for /f "tokens=2 delims=:" %%C in ('chcp') do set "FOX_CP=%%C"
chcp 65001 >nul
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -Command ^
 "$ErrorActionPreference='Stop';" ^
 "function CheckClosed {" ^
 " if(Get-Process -Name 'My Fox Tomboy' -ErrorAction SilentlyContinue){throw 'Закройте игру и повторите попытку.'};" ^
 "};" ^
 "function Hash($p){" ^
 " if(![IO.File]::Exists($p)){throw ('Не найден файл '+$p)};" ^
 " if([IO.File]::GetAttributes($p) -band [IO.FileAttributes]::ReparsePoint){throw ('Ссылка вместо файла '+$p)};" ^
 " $a=[Security.Cryptography.SHA256]::Create();" ^
 " $f=[IO.File]::OpenRead($p);" ^
 " try{[BitConverter]::ToString($a.ComputeHash($f)).Replace('-','')}" ^
 " finally{$f.Dispose();$a.Dispose()};" ^
 "};" ^
 "function Verify($p,$h){" ^
 " if((Hash $p) -ne $h){throw ('Файл изменён или другой версии: '+$p)};" ^
 "};" ^
 "function CopyChecked($from,$to,$h){" ^
 " [IO.File]::Copy($from,$to);" ^
 " Verify $to $h;" ^
 "};" ^
 "try{" ^
 " $dir=[IO.Path]::GetDirectoryName($env:FOX_CMD);" ^
 " $exe=$dir+'\My Fox Tomboy.exe';" ^
 " $cfg=$dir+'\override.cfg';" ^
 " $gd=$dir+'\fox_ru.gd';" ^
 " $orig=$exe+'.original';" ^
 " $data=$dir+'\ru.json';" ^
 " $h1='A1DF8767AB358686A4FAE6FA0FFB4AE2E4EF17E1ABE3D0FE59D6EE3E0D987179';" ^
 " $h2='8D4B22C7C2E36E7A3EE87E9CF8317C59D8CC63970D8AB2AA4CF2CCA811BE8E8D';" ^
 " $hc='08E962B9C211B908D2896FA2143E825E384706BE382695F23B16CB800A05862A';" ^
 " $hg='0AB545DB1F9CA7E08B9BA480FE681CA114FE357E618DDD1BA9AF9FFD0906DE37';" ^
 " Write-Host 'My Fox Tomboy | Русификатор 1.6';" ^
 " if(![IO.File]::Exists($exe)){throw 'Скопируйте Install.cmd, ru.json и оба файла .data в папку с My Fox Tomboy.exe.'};" ^
 " Write-Host $dir;" ^
 " $mode=Read-Host '1 — установить, 2 — удалить, 0 — выход';" ^
 " if($mode -notin '1','2'){exit 0};" ^
 " CheckClosed;" ^
 " $base=$dir+'\Fox-RU-Backup';" ^
 " if((Test-Path -LiteralPath $base) -and ([IO.File]::GetAttributes($base) -band [IO.FileAttributes]::ReparsePoint)){throw 'Ссылка вместо папки копий.'};" ^
 " $b=$base+'\'+(Get-Date -Format yyyyMMdd-HHmmss-fff);" ^
 " $tmp=$dir+'\'+[IO.Path]::GetRandomFileName();" ^
 " $changed=$false;" ^
 " $created=$false;" ^
 " $madeGD=$false;" ^
 " $madeCfg=$false;" ^
 " $madeOrig=$false;" ^
 " if($mode -eq '1'){" ^
 "  if((Hash $exe) -eq $h2){throw 'Перевод уже установлен.'};" ^
 "  Verify $exe $h1;" ^
 "  foreach($p in $cfg,$gd,$orig){if(Test-Path -LiteralPath $p){throw ('Уже существует '+$p)}};" ^
 "  Verify ($dir+'\fox_ru.cfg.data') $hc;" ^
 "  Verify ($dir+'\fox_ru.gd.data') $hg;" ^
 "  Verify $data '6E395F034AF0AABC448A048C639A8F42234162FBC3D4BBF233E9372736A9C5D7';" ^
 "  $patch=ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($data));" ^
 "  try{" ^
 "   [IO.File]::Copy($exe,$tmp);" ^
 "   $created=$true;" ^
 "   $f=[IO.File]::Open($tmp,'Open','Write','None');" ^
 "   try{" ^
 "    foreach($pair in $patch){" ^
 "     $f.Position=[long]$pair[0];" ^
 "     $bytes=[Convert]::FromBase64String($pair[1]);" ^
 "     $f.Write($bytes,0,$bytes.Length);" ^
 "    };" ^
 "   }finally{$f.Dispose()};" ^
 "   Verify $tmp $h2;" ^
 "   CheckClosed;" ^
 "   [IO.File]::Copy($exe,$orig);" ^
 "   $madeOrig=$true;" ^
 "   Verify $orig $h1;" ^
 "   [IO.File]::Copy(($dir+'\fox_ru.gd.data'),$gd);" ^
 "   $madeGD=$true;" ^
 "   Verify $gd $hg;" ^
 "   [IO.File]::Copy(($dir+'\fox_ru.cfg.data'),$cfg);" ^
 "   $madeCfg=$true;" ^
 "   Verify $cfg $hc;" ^
 "   Verify $exe $h1;" ^
 "   CheckClosed;" ^
 "   [IO.File]::Replace($tmp,$exe,[NullString]::Value);" ^
 "   $changed=$true;" ^
 "   Verify $exe $h2;" ^
 "  }catch{" ^
 "   if($changed){Verify $orig $h1;[IO.File]::Copy($orig,$exe,$true);Verify $exe $h1};" ^
 "   if($madeCfg){[IO.File]::Delete($cfg)};" ^
 "   if($madeGD){[IO.File]::Delete($gd)};" ^
 "   if($madeOrig){[IO.File]::Delete($orig)};" ^
 "   throw;" ^
 "  }finally{if($created -and [IO.File]::Exists($tmp)){[IO.File]::Delete($tmp)}};" ^
 "  Write-Host 'Перевод установлен. Запустите игру через Steam.';" ^
 " }else{" ^
 "  Verify $orig $h1;" ^
 "  Verify $exe $h2;" ^
 "  Verify $cfg $hc;" ^
 "  Verify $gd $hg;" ^
 "  [void][IO.Directory]::CreateDirectory($b);" ^
 "  $prev=$b+'\My Fox Tomboy.exe';" ^
 "  CopyChecked $exe $prev $h2;" ^
 "  CopyChecked $gd ($b+'\fox_ru.gd') $hg;" ^
 "  CopyChecked $cfg ($b+'\override.cfg') $hc;" ^
 "  CopyChecked $orig ($b+'\My Fox Tomboy.exe.original') $h1;" ^
 "  CheckClosed;" ^
 "  Verify $exe $h2;" ^
 "  Verify $orig $h1;" ^
 "  try{" ^
 "   [IO.File]::Replace($orig,$exe,[NullString]::Value);" ^
 "   $changed=$true;" ^
 "   Verify $exe $h1;" ^
 "   Verify $cfg $hc;" ^
 "   Verify $gd $hg;" ^
 "   [IO.File]::Delete($cfg);" ^
 "   [IO.File]::Delete($gd);" ^
 "  }catch{" ^
 "   if($changed){" ^
 "    CopyChecked ($b+'\My Fox Tomboy.exe.original') $orig $h1;" ^
 "    [IO.File]::Copy($prev,$exe,$true);" ^
 "    if(![IO.File]::Exists($gd)){CopyChecked ($b+'\fox_ru.gd') $gd $hg};" ^
 "    if(![IO.File]::Exists($cfg)){CopyChecked ($b+'\override.cfg') $cfg $hc};" ^
 "   };" ^
 "   throw;" ^
 "  };" ^
 "  Write-Host 'Оригинал восстановлен.';" ^
 " };" ^
 "}catch{Write-Host $_.Exception.Message -ForegroundColor Red;exit 1};" ^
 "exit 0;"
set "result=%errorlevel%"
echo Нажмите любую клавишу для выхода.
pause >nul
if defined FOX_CP chcp %FOX_CP% >nul
exit /b %result%
