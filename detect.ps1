if (Test-Path "C:\user_added.txt") {
    Write-Output "Detected"
    exit 0
}

Write-Output "NotDetected"
exit 1