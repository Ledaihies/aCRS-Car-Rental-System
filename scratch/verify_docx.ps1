Add-Type -AssemblyName System.IO.Compression.FileSystem

foreach ($path in @("C:\Users\ledai\Downloads\SRS_backup.docx", "C:\Users\ledai\Downloads\SRS.docx")) {
    $zip = [System.IO.Compression.ZipFile]::OpenRead($path)
    $docEntry = $zip.GetEntry("word/document.xml")
    $file = Get-Item $path
    Write-Output ($file.Name + ": Valid Zip! Total entries=" + $zip.Entries.Count + ", docXml=" + ($docEntry -ne $null) + ", Size=" + [math]::Round($file.Length / 1MB, 2) + " MB, Modified=" + $file.LastWriteTime)
    $zip.Dispose()
}
