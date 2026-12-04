Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$sourceDir = "E:\aCRS-SWP391\scratch\srs_backup_extracted"
$destZip = "C:\Users\ledai\Downloads\SRS_backup.docx"

if (Test-Path $destZip) {
    Remove-Item -Force $destZip
}

$zip = [System.IO.Compression.ZipFile]::Open($destZip, [System.IO.Compression.ZipArchiveMode]::Create)

$files = Get-ChildItem -Path $sourceDir -Recurse -File
foreach ($file in $files) {
    $relPath = $file.FullName.Substring($sourceDir.Length + 1).Replace("\", "/")
    $compression = [System.IO.Compression.CompressionLevel]::Optimal
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $relPath, $compression) | Out-Null
}

$zip.Dispose()
Write-Output "Successfully repacked SRS_backup.docx with forward slashes!"

# Also copy to SRS.docx for consistency
Copy-Item -Path $destZip -Destination "C:\Users\ledai\Downloads\SRS.docx" -Force
Write-Output "Successfully copied to SRS.docx as well!"
