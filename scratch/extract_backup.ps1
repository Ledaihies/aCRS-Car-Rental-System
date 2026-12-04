Add-Type -AssemblyName System.IO.Compression.FileSystem
$src = "C:\Users\ledai\Downloads\SRS_backup.docx"
$dst = "E:\aCRS-SWP391\scratch\srs_backup_extracted"
if (Test-Path $dst) {
    Remove-Item -Recurse -Force $dst
}
[System.IO.Compression.ZipFile]::ExtractToDirectory($src, $dst)
Write-Output "Successfully extracted SRS_backup.docx!"
