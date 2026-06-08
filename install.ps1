$UserName = (Get-CimInstance Win32_ComputerSystem).UserName

if ([string]::IsNullOrWhiteSpace($UserName)) {
    $Explorer = Get-CimInstance Win32_Process -Filter "Name = 'explorer.exe'" | Select-Object -First 1

    if ($Explorer) {
        $Owner = Invoke-CimMethod -InputObject $Explorer -MethodName GetOwner
        if ($Owner.ReturnValue -eq 0 -and $Owner.User) {
            $UserName = "$($Owner.Domain)\$($Owner.User)"
        }
    }
}

if ([string]::IsNullOrWhiteSpace($UserName)) {
    $Logons = Get-CimInstance Win32_LogonSession | Where-Object { $_.LogonType -in 2, 10 }
    foreach ($Logon in $Logons) {
        $Links = Get-CimAssociatedInstance -InputObject $Logon -Association Win32_LoggedOnUser
        foreach ($Link in $Links) {
            if ($Link.Name -and $Link.Domain -and $Link.Name -ne "DWM-1" -and $Link.Name -ne "UMFD-0") {
                $UserName = "$($Link.Domain)\$($Link.Name)"
                break
            }
        }
        if ($UserName) { break }
    }
}

if (-not $UserName) {
    Write-Output "No logged in user found"
    exit 1
}

Add-LocalGroupMember -Group "Administrators" -Member $UserName -ErrorAction Stop
Write-Output "Added $UserName to Administrators"
$UserName | Out-File "C:\user_added.txt" -Encoding utf8 -Force

exit 1707