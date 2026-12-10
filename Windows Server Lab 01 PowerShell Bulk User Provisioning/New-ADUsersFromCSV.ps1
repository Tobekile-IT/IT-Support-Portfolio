Import-Module ActiveDirectory

$CsvPath = "C:\Scripts\AD-Onboarding\new_hires.csv"
$LogPath = "C:\Scripts\AD-Onboarding\Onboarding_Log_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
$DefaultPassword = ConvertTo-SecureString "Corp@2026!Temp" -AsPlainText -Force

$Users = Import-Csv -Path $CsvPath
$Results = @()

foreach ($User in $Users) {
    $Sam = $User.Username
    $UPN = "$Sam@corp.local"
    $FullName = "$($User.FirstName) $($User.LastName)"

    try {
        $ExistingUser = Get-ADUser -Filter "SamAccountName -eq '$Sam'" -ErrorAction SilentlyContinue

        if ($ExistingUser) {
            Write-Warning "SKIPPED: $FullName ($Sam) already exists in Active Directory."
            $Status = "Skipped - Duplicate Account"
        }
        else {
            New-ADUser `
                -Name $FullName `
                -GivenName $User.FirstName `
                -Surname $User.LastName `
                -SamAccountName $Sam `
                -UserPrincipalName $UPN `
                -Department $User.Department `
                -Title $User.JobTitle `
                -Path $User.OUPath `
                -AccountPassword $DefaultPassword `
                -ChangePasswordAtLogon $true `
                -Enabled $true `
                -ErrorAction Stop

            Add-ADGroupMember -Identity $User.GroupName -Members $Sam -ErrorAction Stop

            Write-Host "SUCCESS: Created $FullName ($Sam) and added to $($User.GroupName)." -ForegroundColor Green
            $Status = "Created & Group Assigned"
        }
    }
    catch {
        Write-Host "ERROR: Failed processing $FullName ($Sam) - $($_.Exception.Message)" -ForegroundColor Red
        $Status = "Failed - $($_.Exception.Message)"
    }

    $Results += [PSCustomObject]@{
        Timestamp  = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
        FullName   = $FullName
        Username   = $Sam
        Department = $User.Department
        Group      = $User.GroupName
        Status     = $Status
    }
}

$Results | Export-Csv -Path $LogPath -NoTypeInformation
Write-Host "`nAudit log saved to: $LogPath" -ForegroundColor Cyan
