Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$sourceDir = "E:\aCRS-SWP391\scratch\srs_extracted"
$destZip = "C:\Users\ledai\Downloads\SRS.docx"

if (Test-Path $destZip) {
    Remove-Item -Force $destZip
}

$zip = [System.IO.Compression.ZipFile]::Open($destZip, [System.IO.Compression.ZipArchiveMode]::Create)

$files = Get-ChildItem -Path $sourceDir -Recurse -File
foreach ($file in $files) {
    # Calculate relative path
    $relPath = $file.FullName.Substring($sourceDir.Length + 1).Replace("\", "/")
    
    # Create entry with forward slashes
    $compression = [System.IO.Compression.CompressionLevel]::Optimal
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file.FullName, $relPath, $compression) | Out-Null
}

$zip.Dispose()
Write-Output "Successfully repacked SRS.docx with forward slashes!"
