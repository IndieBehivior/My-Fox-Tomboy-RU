$ErrorActionPreference='Stop'
$expected=@{
 'fox_ru.cfg.data'='08E962B9C211B908D2896FA2143E825E384706BE382695F23B16CB800A05862A'
 'fox_ru.gd.data'='0AB545DB1F9CA7E08B9BA480FE681CA114FE357E618DDD1BA9AF9FFD0906DE37'
 'ru.json'='6E395F034AF0AABC448A048C639A8F42234162FBC3D4BBF233E9372736A9C5D7'
}
function Test-PatchFile($path,$digest){
 if((Get-Item -LiteralPath $path).Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Unexpected link'}
 if((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $digest){throw "Integrity check failed: $path"}
}
foreach($item in $expected.Keys){Test-PatchFile (Join-Path $PSScriptRoot $item) $expected[$item]}
$src=Join-Path $PSScriptRoot 'My Fox Tomboy.exe'
$dst=Join-Path $PSScriptRoot 'My Fox Tomboy.ru.tmp'
Test-PatchFile $src 'A1DF8767AB358686A4FAE6FA0FFB4AE2E4EF17E1ABE3D0FE59D6EE3E0D987179'
$cfg=Join-Path $PSScriptRoot "override.cfg"
$gd=Join-Path $PSScriptRoot "fox_ru.gd"
$bak=$src+".original"
foreach($file in $cfg,$gd,$bak,$dst){if(Test-Path -LiteralPath $file){throw "Already exists $file"}}
$patch=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'ru.json') -Raw | ConvertFrom-Json
$stream=[IO.File]::Open($dst,'CreateNew','Write','None')
try{
$original=[IO.File]::OpenRead($src)
try{$original.CopyTo($stream)}finally{$original.Dispose()}
foreach($pair in $patch){
$stream.Position=[long]$pair[0]
$data=[Convert]::FromBase64String($pair[1])
$stream.Write($data,0,$data.Length)
}
}finally{$stream.Dispose()}
if((Get-FileHash -LiteralPath $dst).Hash -ne "8D4B22C7C2E36E7A3EE87E9CF8317C59D8CC63970D8AB2AA4CF2CCA811BE8E8D"){throw "Patch failed"}
[IO.File]::Copy($src,$bak)
if((Get-FileHash -LiteralPath $bak).Hash -ne (Get-FileHash -LiteralPath $src).Hash){throw "Backup failed"}
[IO.File]::Copy("$PSScriptRoot\fox_ru.gd.data",$gd)
[IO.File]::Copy("$PSScriptRoot\fox_ru.cfg.data",$cfg)
Test-PatchFile $gd $expected["fox_ru.gd.data"]
Test-PatchFile $cfg $expected["fox_ru.cfg.data"]
Test-PatchFile $bak "A1DF8767AB358686A4FAE6FA0FFB4AE2E4EF17E1ABE3D0FE59D6EE3E0D987179"
[IO.File]::Replace($dst,$src,[NullString]::Value)


