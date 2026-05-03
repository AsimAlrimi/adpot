### Attacks

## Network-based Attacks

# LDAP Relay Attack
function Set-LdapRelay {
    param (
        [ValidateSet("0", "1")]
        [string]$Value
    )

    $path = "HKLM:\SYSTEM\CurrentControlSet\Services\NTDS\Parameters"
    $name = "LdapServerIntegrity"

    if ($Value -eq "1") {
        Set-ItemProperty -Path $path -Name $name -Value 2 -Type DWord
        Write-Host "LDAP Relay Attack has been enabled"
    }
    else {
        Set-ItemProperty -Path $path -Name $name -Value 0 -Type DWord
        Write-Host "LDAP Relay Attack has been disabled"
    }
}

function Get-LdapRelay {
    $value = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\NTDS\Parameters" -Name "LdapServerIntegrity" -ErrorAction SilentlyContinue).LdapServerIntegrity

    if ($value -eq 2) {
        return 1  # Vulnerable (LDAP Relay possible)
    } else {
        return 0  # Protected (LDAP Relay blocked)
    }
}


# LLMNR Poisoning Attack
function Set-LlmnrPoisoning {
    param (
        [ValidateSet("0", "1")]
        [string]$Value
    )

    $path = "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient"
    $name = "EnableMulticast"

    if ($Value -eq "1") {
        Set-ItemProperty -Path $path -Name $name -Value 1
        Write-Host "LLMNR Poisoning Attack has been enabled"
    }
    else {
        Set-ItemProperty -Path $path -Name $name -Value 0
        Write-Host "LLMNR Poisoning Attack has been disabled"
    }
}

function Get-LlmnrPoisoning {
    $regValue = Get-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\DNSClient" -Name "EnableMulticast" -ErrorAction SilentlyContinue
    
    if ($regValue -and $regValue.EnableMulticast -eq 1) {
        return 1
    } else {
        return 0
    }
}


# NetBIOS Poisoning Attack
function Set-NBTNSPoisoning {
    param(
        [ValidateSet(0,1)]
        [int]$Value
    )

    # Set NetBIOS value: 1=Default, 0=Force-enabled (vulnerable)
    if ($Value -eq 1) {
        $NetbiosValue = 1  # Normal mode
    }
    else {
        $NetbiosValue = 2  # Force-enabled (vulnerable to poisoning)
    }

    # Apply to all network adapters
    Get-NetAdapter | ForEach-Object {
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces\Tcpip_$($_.InterfaceGuid)" -Name NetbiosOptions -Value $NetbiosValue
    }

    Write-Host "NetBIOS set to $NetbiosValue (1=Normal, 2=Forced)" -ForegroundColor Cyan
}

function Get-NBTNSPoisoning {
    # Get NetBIOS value from first network adapter
    $NetbiosValue = (Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces\Tcpip_$(Get-NetAdapter | Select-Object -First 1 | ForEach-Object InterfaceGuid)").NetbiosOptions
    
    # Return 1 if value is 1, return 0 if value is 2
    if ($NetbiosValue -eq 2) {
        return 0
    }
    else {
        return 1
    }
}


# SMB Relay Attack
function Set-SmbRelay {
    param (
        [ValidateSet("0", "1")]
        [string]$Value
    )

    $path = "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"
    $name = "RequireSecuritySignature"

    if ($Value -eq "1") {
        Set-ItemProperty -Path $path -Name $name -Value 0 -Type DWord
        Write-Host "SMB Relay Attack has been enabled"
    }
    else {
        Set-ItemProperty -Path $path -Name $name -Value 1 -Type DWord
        Write-Host "SMB Relay Attack has been disabled"
    }
}

function Get-SmbRelay {
    $value = Get-ItemPropertyValue -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" -Name "RequireSecuritySignature" -ErrorAction SilentlyContinue
    
    if ($value -eq 0 -or $null -eq $value) {
        return 1  # Vulnerable (SMB Relay possible)
    } else {
        return 0  # Protected (SMB Relay blocked)
    }
}


## User-based Attacks

# ASREProast Attack
function Set-ASREProast {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value,
        
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    Set-ADAccountControl -Identity $User -DoesNotRequirePreAuth:($Value -eq 1)
}

function Get-ASREProast {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $userProps = Get-ADUser -Identity $User -Properties "DoesNotRequirePreAuth"
    return [int][bool]$userProps.DoesNotRequirePreAuth
}

# DCSync Attack
function Set-DcsyncAttack {
    param (
        [ValidateSet("0", "1")]
        [string]$Value,
        [string]$User
    )

    # Define the replication rights GUIDs
    $ReplicationRights = @{
        "ReplicateDirectoryChanges" = "1131f6aa-9c07-11d1-f79f-00c04fc2dcd2"
        "ReplicateDirectoryChangesAll" = "1131f6ad-9c07-11d1-f79f-00c04fc2dcd2"
        "ReplicateDirectoryChangesInFilteredSet" = "89e95b76-444d-4c62-991a-0facbeda640c"
    }

    # Get domain information
    $RootDSE = [ADSI]"LDAP://RootDSE"
    $DomainDN = $RootDSE.defaultNamingContext
    $DomainObject = [ADSI]("LDAP://$DomainDN")

    # Get user SID (handle both DOMAIN\user and plain user formats)
    $ADUser = Get-ADUser $User
    $SID = $ADUser.SID
    $UsernameWithDomain = $ADUser.UserPrincipalName -replace '@.*$' -replace '^(.+)$', '$1'  # Gets username without domain

    if ($Value -eq "1") {
        # Grant permissions
        foreach ($guid in $ReplicationRights.Values) {
            $ACE = New-Object System.DirectoryServices.ActiveDirectoryAccessRule(
                $SID,
                "ExtendedRight",
                "Allow",
                [Guid]$guid
            )
            
            $Security = $DomainObject.ObjectSecurity
            $Security.AddAccessRule($ACE)
            $DomainObject.ObjectSecurity = $Security
            $DomainObject.CommitChanges()

            Write-Host "Granted $guid to $User"
        }
        Write-Host "All DCSync permissions granted successfully to $User"
    }
    else {
        # Revoke permissions - using the same ADSI approach as grant for consistency
        $Security = $DomainObject.ObjectSecurity
        $removedAny = $false

        foreach ($guid in $ReplicationRights.Values) {
            # Find all ACEs that match our user and the specific right
            $rulesToRemove = $Security.GetAccessRules($true, $false, [System.Security.Principal.SecurityIdentifier]) | 
                Where-Object {
                    $_.IdentityReference -eq $SID -and 
                    $_.ObjectType.ToString() -eq $guid -and 
                    $_.AccessControlType -eq "Allow"
                }

            if ($rulesToRemove) {
                foreach ($rule in $rulesToRemove) {
                    $Security.RemoveAccessRule($rule) | Out-Null
                    $removedAny = $true
                    Write-Host "Removed permission with GUID $guid"
                }
            }
        }

        if ($removedAny) {
            $DomainObject.ObjectSecurity = $Security
            $DomainObject.CommitChanges()
            Write-Host "DCSync permissions removed successfully from $User"
        }
        else {
            Write-Host "No DCSync permissions found for $User"
        }
    }
}

function Get-DcsyncAttack {
    param (
        [string]$User
    )

    # Define the replication rights GUIDs
    $ReplicationRights = @{
        "ReplicateDirectoryChanges" = "1131f6aa-9c07-11d1-f79f-00c04fc2dcd2"
        "ReplicateDirectoryChangesAll" = "1131f6ad-9c07-11d1-f79f-00c04fc2dcd2"
        "ReplicateDirectoryChangesInFilteredSet" = "89e95b76-444d-4c62-991a-0facbeda640c"
    }

    # Get domain information
    $RootDSE = [ADSI]"LDAP://RootDSE"
    $DomainDN = $RootDSE.defaultNamingContext
    $DomainObject = [ADSI]("LDAP://$DomainDN")

    # Get user SID
    try {
        $ADUser = Get-ADUser $User
        $SID = $ADUser.SID
    }
    catch {
        Write-Warning "User $User not found"
        return 0
    }

    # Get the domain object's security descriptor
    $Security = $DomainObject.ObjectSecurity
    $AccessRules = $Security.GetAccessRules($true, $false, [System.Security.Principal.SecurityIdentifier])

    # Check for each required right
    $hasAllRights = $true
    foreach ($guid in $ReplicationRights.Values) {
        $hasRight = $false
        
        foreach ($rule in $AccessRules) {
            if ($rule.IdentityReference -eq $SID -and 
                $rule.ObjectType.ToString() -eq $guid -and 
                $rule.AccessControlType -eq "Allow") {
                $hasRight = $true
                break
            }
        }

        if (-not $hasRight) {
            $hasAllRights = $false
            break
        }
    }

    return [int]$hasAllRights
}


# Kerberoasting Attack
function Set-KerberoastingAttack {
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0, 1)]
        [int]$Value,

        [Parameter(Mandatory=$true)]
        [string]$User
    )

    # Update the DNS suffix to match your AD domain (example: corp.local).
    $SPN = "HTTP/$User.example.local"

    if ($Value -eq 1) {
        Set-ADUser -Identity $User -ServicePrincipalNames @{Add=$SPN}
        Write-Host "[+] SPN added: '$SPN' -> '$User'" -ForegroundColor Green
    } 
    else {
        Set-ADUser -Identity $User -ServicePrincipalNames @{Remove=$SPN}
        Write-Host "[+] SPN removed: '$SPN' <- '$User'" -ForegroundColor Red
    }
}

function Get-KerberoastingAttack {
    param (
        [Parameter(Mandatory=$true)]
        [string]$User
    )
    Set-SmbRelay -Value {value}
    $SPN = (Get-ADUser -Identity $User -Properties ServicePrincipalName).ServicePrincipalName
    if ($SPN) {
        return 1
    } else {
        return 0
    }
}


# gMSA Users Group Attack
function Set-gMSAUsersGroup {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value,
        
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $gMSAGroup = Get-ADGroup -Identity "gMSA_Users"
    $userObj = Get-ADUser -Identity $User

    if ($Value -eq 1) {
        Add-ADGroupMember -Identity $gMSAGroup -Members $userObj
        Write-Host "Successfully added $User to gMSA Users group."
    }
    else {
        Remove-ADGroupMember -Identity $gMSAGroup -Members $userObj -Confirm:$false
        Write-Host "Successfully removed $User from gMSA Users group."
    }
}

function Get-gMSAUsersGroup {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $gMSAGroup = Get-ADGroup -Identity "gMSA_Users"
    $userObj = Get-ADUser -Identity $User
    $isMember = Get-ADGroupMember -Identity $gMSAGroup | Where-Object {$_.DistinguishedName -eq $userObj.DistinguishedName}

    if ($isMember) {
        return 1
    } else {
        return 0
    }
}


### Decoys
# Account Lockout Attack
function Set-AccountLockout {
    param (
        [ValidateSet("0", "1")]
        [string]$Value
    )
    
    if ($Value -eq "1") {
        net accounts /lockoutthreshold:5
        net accounts /lockoutduration:10
        net accounts /lockoutwindow:10
    }
    else {
    	net accounts /lockoutthreshold:0	
    }
}

function Get-AccountLockout {

    $threshold = (net accounts | Select-String "Lockout threshold").ToString() -replace '\D+', ''
    if ([int]$threshold -eq 0) {
        return 0
    } else {
        return 1
    }
}


# NTLM Authentication Restrict Attack
function Set-NTLMAuthRestrict {
    param (
        [ValidateSet("0", "1")]
        [string]$Value
    )   

    if ($Value -eq "1") {
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0" -Name "RestrictSendingNTLMTraffic" -Value 2
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0" -Name "RestrictReceivingNTLMTraffic" -Value 2
	Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\NetLogon\Parameters" -Name "RestrictNTLMInDomain" -Value 7
        Write-Host "NTLM Authentication Restrict has been enabled"
    }
    else {
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0" -Name "RestrictSendingNTLMTraffic" -Value 0
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0" -Name "RestrictReceivingNTLMTraffic" -Value 0
	Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\NetLogon\Parameters" -Name "RestrictNTLMInDomain" -Value 0
        Write-Host "NTLM Authentication Restrict has been disabled"
    }
}

function Get-NTLMAuthRestrict {
    param (
        [ValidateSet("0", "1")]
        [string]$Value
    )

    $regValue1 = Get-ItemPropertyValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0" -Name "RestrictSendingNTLMTraffic"
    $regValue2 = Get-ItemPropertyValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa\MSV1_0" -Name "RestrictReceivingNTLMTraffic"
    $regValue3 = Get-ItemPropertyValue -Path "HKLM:\SYSTEM\CurrentControlSet\Services\NetLogon\Parameters" -Name "RestrictNTLMInDomain"

    if ($regValue1 -eq "2" -and $regValue2 -eq "2" -and $regValue3 -eq "7") {
    	return 1
    } else {	
    	return 0
    }  
}


# Restrict Cmd Attack
function Set-RestrictCmd {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value,
        
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $cmdGroup = Get-ADGroup -Identity "Cmd Restriction"
    $userObj = Get-ADUser -Identity $User
    if ($Value -eq 1) {
        Add-ADGroupMember -Identity $cmdGroup -Members $userObj
        Write-Host "Successfully added $User to Cmd Restriction group."
    }
    else {
        Remove-ADGroupMember -Identity $cmdGroup -Members $userObj -Confirm:$false
        Write-Host "Successfully removed $User from Cmd Restriction group."
    }
}

function Get-RestrictCmd {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $cmdGroup = Get-ADGroup -Identity "Cmd Restriction"
    $userObj = Get-ADUser -Identity $User
    $isMember = Get-ADGroupMember -Identity $cmdGroup | Where-Object {$_.DistinguishedName -eq $userObj.DistinguishedName}

    if ($isMember) {
        return 1
    } else {
        return 0
    }
}


# Restrict Powershell Attack
function Set-RestrictPowershell {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value,
        
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $powershellGroup = Get-ADGroup -Identity "Powershell Restriction"
    $userObj = Get-ADUser -Identity $User

    if ($Value -eq 1) {
        Add-ADGroupMember -Identity $powershellGroup -Members $userObj
        Write-Host "Successfully added $User to Powershell Restriction group."
    }
    else {
        Remove-ADGroupMember -Identity $powershellGroup -Members $userObj -Confirm:$false
        Write-Host "Successfully removed $User from Powershell Restriction group."
    }
}

function Get-RestrictPowershell {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $powershellGroup = Get-ADGroup -Identity "Powershell Restriction"
    $userObj = Get-ADUser -Identity $User
    $isMember = Get-ADGroupMember -Identity $powershellGroup | Where-Object {$_.DistinguishedName -eq $userObj.DistinguishedName}

    if ($isMember) {
        return 1
    } else {
        return 0
    }
}


# Protected Users Group Attack
function Set-ProtectedUsersGroup {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value,
        
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $protectedGroup = Get-ADGroup -Identity "Protected Users"
    $userObj = Get-ADUser -Identity $User

    if ($Value -eq 1) {
        Add-ADGroupMember -Identity $protectedGroup -Members $userObj
        Write-Host "Successfully added $User to Protected Users group."
    }
    else {
        Remove-ADGroupMember -Identity $protectedGroup -Members $userObj -Confirm:$false
        Write-Host "Successfully removed $User from Protected Users group."
    }
}

function Get-ProtectedUsersGroup {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $protectedGroup = Get-ADGroup -Identity "Protected Users"
    $userObj = Get-ADUser -Identity $User
    $isMember = Get-ADGroupMember -Identity $protectedGroup | Where-Object {$_.DistinguishedName -eq $userObj.DistinguishedName}

    if ($isMember) {
        return 1
    } else {
        return 0
    }
}


# Remote Desktop Users Group Attack
function Set-RemoteDesktopUsersGroup {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value,
        
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $remoteDesktopGroup = Get-ADGroup -Identity "Remote Desktop Users"
    $userObj = Get-ADUser -Identity $User

    if ($Value -eq 1) {
        Add-ADGroupMember -Identity $remoteDesktopGroup -Members $userObj
        Write-Host "Successfully added $User to Remote Desktop Users group."
    }
    else {
        Remove-ADGroupMember -Identity $remoteDesktopGroup -Members $userObj -Confirm:$false
        Write-Host "Successfully removed $User from Remote Desktop Users group."
    }
}

function Get-RemoteDesktopUsersGroup {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $remoteDesktopGroup = Get-ADGroup -Identity "Remote Desktop Users"
    $userObj = Get-ADUser -Identity $User
    $isMember = Get-ADGroupMember -Identity $remoteDesktopGroup | Where-Object {$_.DistinguishedName -eq $userObj.DistinguishedName}

    if ($isMember) {
        return 1
    } else {
        return 0
    }
}


# Remote Management Users Group Attack
function Set-RemoteManagementUsersGroup {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value,
        
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $remoteManagementGroup = Get-ADGroup -Identity "Remote Management Users"
    $userObj = Get-ADUser -Identity $User

    if ($Value -eq 1) {
        Add-ADGroupMember -Identity $remoteManagementGroup -Members $userObj
        Write-Host "Successfully added $User to Remote Management Users group."
    }
    else {
        Remove-ADGroupMember -Identity $remoteManagementGroup -Members $userObj -Confirm:$false
        Write-Host "Successfully removed $User from Remote Management Users group."
    }
}

function Get-RemoteManagementUsersGroup {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $remoteManagementGroup = Get-ADGroup -Identity "Remote Management Users"
    $userObj = Get-ADUser -Identity $User
    $isMember = Get-ADGroupMember -Identity $remoteManagementGroup | Where-Object {$_.DistinguishedName -eq $userObj.DistinguishedName}

    if ($isMember) {
        return 1
    } else {
        return 0
    }
}


### CVEs

# PrintNightmare Attack
function Set-PrintNightmare {
    param (
        [ValidateSet("0","1")]
        [string]$Value
    )

    if ($Value -eq "1") {
        Set-Service -Name Spooler -StartupType Automatic
        Start-Service -Name Spooler
        Write-Host "Print Spooler enabled and started"
    }
    else {
        Stop-Service -Name Spooler -Force
        Set-Service -Name Spooler -StartupType Disabled
        Write-Host "Print Spooler disabled and stopped"
    }
}

function Get-PrintNightmare {
    $service = Get-Service -Name Spooler -ErrorAction SilentlyContinue
    
    if ($service -and $service.Status -eq 'Running') {
        return 1
    }
    else {
        return 0
    }
}


# ZeroLogon Attack
function Set-ZeroLogon {
    param (
        [ValidateSet("0","1")]
        [string]$Value
    )

    if ($Value -eq "1") {
        Set-Service -Name netlogon -StartupType Automatic
        Start-Service -Name netlogon
        Write-Host "Netlogon enabled and started"
    }
    else {
        Stop-Service -Name netlogon -Force
        Set-Service -Name netlogon -StartupType Disabled
        Write-Host "Netlogon disabled and stopped"
    }
}

function Get-ZeroLogon {
    $service = Get-Service -Name netlogon -ErrorAction SilentlyContinue
    
    if ($service -and $service.Status -eq 'Running') {
        return 1
    }
    else {
        return 0
    }
}


### Enumeration Attacks

# LDAP Null Session Attack
function Set-LdapNullSession {
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value
    )

    $ldapNullSessionGroup = Get-ADGroup -Identity "Pre-Windows 2000 Compatible Access"
    $groupDN = $ldapNullSessionGroup.DistinguishedName
    $groupEntry = [ADSI]("LDAP://$groupDN")

    $anonymousLogonSid = "S-1-5-7"

    if ($Value -eq 1) {
        $groupEntry.Add("LDAP://<SID=$anonymousLogonSid>") | Out-Null
        Write-Host "Successfully added ANONYMOUS LOGON to Pre-Windows 2000 Compatible Access group."
    }
    else {
        $groupEntry.Remove("LDAP://<SID=$anonymousLogonSid>") | Out-Null
        Write-Host "Successfully removed ANONYMOUS LOGON from Pre-Windows 2000 Compatible Access group."
    }
}

function Get-LdapNullSession {
    $ldapNullSessionGroup = Get-ADGroup -Identity "Pre-Windows 2000 Compatible Access" -Properties Member
    $groupMembers = $ldapNullSessionGroup.Member

    $anonymousLogonSid = "S-1-5-7"

    foreach ($member in $groupMembers) {
        $memberSid = (Get-ADObject $member -Properties objectSid).objectSid.Value
        if ($memberSid -eq $anonymousLogonSid) {
            return 1
        }
    }

    return 0
}


# SMB Null Session Attack
function Set-SmbNullSession {
    param (
    	[ValidateSet("0", "1")]
    	[string]$Value
    )
    $path = "HKLM:\System\CurrentControlSet\Control\Lsa"
    
    if ($Value -eq "1") {
        Set-ItemProperty -Path $path -Name "RestrictAnonymous" -Value 0
        Set-ItemProperty -Path $path -Name "RestrictAnonymousSAM" -Value 0
        Set-ItemProperty -Path $path -Name "EveryoneIncludesAnonymous" -Value 1
        Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Services\LanmanServer\Parameters" -Name "restrictnullsessaccess" -Value 0
        
    }
    else {
        Set-ItemProperty -Path $path -Name "RestrictAnonymous" -Value 1
        Set-ItemProperty -Path $path -Name "RestrictAnonymousSAM" -Value 1
        Set-ItemProperty -Path $path -Name "EveryoneIncludesAnonymous" -Value 0
        Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Services\LanmanServer\Parameters" -Name "restrictnullsessaccess" -Value 1
    }
}

function Get-SmbNullSession {
    $path = "HKLM:\System\CurrentControlSet\Control\Lsa"
    $serverPath = "HKLM:\System\CurrentControlSet\Services\LanmanServer\Parameters"
    
    $restrictAnonymous = Get-ItemPropertyValue -Path $path -Name "RestrictAnonymous" -ErrorAction Stop
    $restrictAnonymousSAM = Get-ItemPropertyValue -Path $path -Name "RestrictAnonymousSAM" -ErrorAction Stop
    $everyoneIncludesAnonymous = Get-ItemPropertyValue -Path $path -Name "EveryoneIncludesAnonymous" -ErrorAction Stop
    $restrictNullSessAccess = Get-ItemPropertyValue -Path $serverPath -Name "restrictnullsessaccess" -ErrorAction Stop
        

    if ($restrictAnonymous -eq 0 -and $restrictAnonymousSAM -eq 0 -and $everyoneIncludesAnonymous -eq 1 -and $restrictNullSessAccess -eq 0) {
        return 1
    }
    else {
        return 0
    }
}

### Old Protocols

# NTLMv1 Protocol Attack
function Set-NTLMv1Protocol {
    param (
        [ValidateSet("0", "1")]
        [string]$Value
    )

    $path = "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa"
    $name = "LmCompatibilityLevel"

    if ($Value -eq "1") {
        Set-ItemProperty -Path $path -Name $name -Value 1 -Type DWord
    }
    else {
        Set-ItemProperty -Path $path -Name $name -Value 5 -Type DWord
    }
}

function Get-NTLMv1Protocol {
    $value = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Lsa" -Name "LmCompatibilityLevel" -ErrorAction SilentlyContinue).LmCompatibilityLevel

    if ($value -eq 1) {
        return 1
    } else {
        return 0
    }
}


# RC4 Protocol Attack
function Set-Rc4Protocol {
    param (
        [ValidateSet("0", "1")]
        [string]$Value
    )

    $path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Kerberos\Parameters"
    $name = "SupportedEncryptionTypes"

    if ($Value -eq "1") {
        Set-ItemProperty -Path $path -Name $name -Value 4 -Type DWord
    }
    else {
        Set-ItemProperty -Path $path -Name $name -Value 24 -Type DWord
    }
}

function Get-Rc4Protocol {
    $value = (Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Kerberos\Parameters" -Name "SupportedEncryptionTypes" -ErrorAction SilentlyContinue).SupportedEncryptionTypes

    if ($value -eq 4) {
        return 1
    } else {
        return 0
    }
}


# SMBv1 Protocol Attack
function Set-SMBv1Protocol {
    param (
        [ValidateSet("0","1")]
        [string]$Value
    )

    if ($Value -eq "1") {
        Set-SmbServerConfiguration -EnableSMB1Protocol $true -Force
        Write-Host "SMBv1 protocol has been enabled."
    }
    else {
        Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force
        Write-Host "SMBv1 protocol has been disabled."
    }
}

function Get-SMBv1Protocol {
    $value = (Get-SmbServerConfiguration).EnableSMB1Protocol
    return [int]$value
}


# SMBv2 Protocol Attack
function Set-SMBv2Protocol {
    param (
        [ValidateSet("0","1")]
        [string]$Value
    )

    if ($Value -eq "1") {
        Set-SmbServerConfiguration -EnableSMB2Protocol $true -Force
        Write-Host "SMBv2 protocol has been enabled."
    }
    else {
        Set-SmbServerConfiguration -EnableSMB2Protocol $false -Force
        Write-Host "SMBv2 protocol has been disabled."
    }
}

function Get-SMBv2Protocol {
    $value = (Get-SmbServerConfiguration).EnableSMB2Protocol
    return [int]$value
}


### Honeytokens

# Winrm Honeytoken Attack
function Set-WinrmHoneyToken {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value,
        
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $taskName = "winrm_task"
    $username = "winrm_svc"

    if ($Value -eq 1) {        
        # Enable the AD account
        Enable-ADAccount -Identity "winrm_svc"

        # Get user SID for monitoring
        $sid = (Get-ADUser -Identity $username -Properties ObjectSid).SID.Value

        # Create the scheduled task to monitor WinRM access
        $action = New-ScheduledTaskAction -Execute "C:\Windows\System32\nslookup.exe" -Argument $User
        $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
        $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -DontStopOnIdleEnd

        # Create the event trigger
        $CIMTriggerClass = Get-CimClass -ClassName MSFT_TaskEventTrigger -Namespace Root/Microsoft/Windows/TaskScheduler:MSFT_TaskEventTrigger
        $trigger = New-CimInstance -CimClass $CIMTriggerClass -ClientOnly
        $trigger.Subscription = @"
<QueryList>
  <Query Id="0" Path="Microsoft-Windows-WinRM/Operational">
    <Select Path="Microsoft-Windows-WinRM/Operational">
      *[System[EventID=91 and Security[@UserID='$sid']]]
    </Select>
  </Query>
</QueryList>
"@
        $trigger.Enabled = $true

        # Register the task
        $task = New-ScheduledTask -Action $action -Principal $principal -Settings $settings -Trigger $trigger
        Register-ScheduledTask -TaskName $taskName -InputObject $task -Force
    }
    else {        
        # Disable the AD account
        Disable-ADAccount -Identity $username

        # Remove scheduled task if it exists
        $taskExists = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
        if ($taskExists) {
            Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
            Write-Verbose "Removed scheduled task: $taskName"
        }
    }
}


function Get-WinrmHoneyToken {
    $user = Get-ADUser -Identity "winrm_svc" -Properties Enabled
    if ($user.Enabled) { 
        return 1
    } else {
        return 0
    }
}

# RDP Honeytoken Attack
function Set-RdpHoneyToken {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value,
        
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $taskName = "rdp_task"
    $username = "rdp_svc"

    if ($Value -eq 1) {        
        # Enable the AD account
        Enable-ADAccount -Identity $username

        # Create the scheduled task to monitor RDP access
        $action = New-ScheduledTaskAction -Execute "C:\Windows\System32\nslookup.exe" -Argument $User
        $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
        $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -DontStopOnIdleEnd

        # Create the event trigger (monitoring for rdp_svc user)
        $CIMTriggerClass = Get-CimClass -ClassName MSFT_TaskEventTrigger -Namespace Root/Microsoft/Windows/TaskScheduler:MSFT_TaskEventTrigger
        $trigger = New-CimInstance -CimClass $CIMTriggerClass -ClientOnly
        $trigger.Subscription = @"
<QueryList>
  <Query Id="0" Path="Microsoft-Windows-TerminalServices-RemoteConnectionManager/Operational">
    <Select Path="Microsoft-Windows-TerminalServices-RemoteConnectionManager/Operational">
      *[System[EventID=1149]] and *[UserData[EventXML[Param1="$username"]]]
    </Select>
  </Query>
</QueryList>
"@
        $trigger.Enabled = $true

        # Register the task
        $task = New-ScheduledTask -Action $action -Principal $principal -Settings $settings -Trigger $trigger
        Register-ScheduledTask -TaskName $taskName -InputObject $task -Force
        
        Write-Verbose "RDP monitoring enabled for user $username"
    }
    else {        
        # Disable the AD account
        Disable-ADAccount -Identity $username

        # Remove scheduled task if it exists
        $taskExists = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
        if ($taskExists) {
            Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
            Write-Verbose "Removed RDP monitoring task: $taskName"
        }
    }
}

function Get-RdpHoneyToken {
    # Update honeytoken account name to match your environment.
    $user = Get-ADUser -Identity "rdp_svc" -Properties Enabled
    if ($user.Enabled) { 
        return 1
    } else {
        return 0
    }
}


function Set-EnumHoneyToken {
    [CmdletBinding()]
    param (
        [Parameter(Mandatory=$true)]
        [ValidateSet(0,1)]
        [int]$Value,
        
        [Parameter(Mandatory=$true)]
        [string]$User
    )

    $taskName = "enum_task"
    # Update honeytoken account name to match your environment.
    $username = "enum_svc"

    if ($Value -eq 1) {        
        # Enable the AD account
        Enable-ADAccount -Identity $username

        # Create the scheduled task to monitor Enum access
        $action = New-ScheduledTaskAction -Execute "C:\Windows\System32\nslookup.exe" -Argument $User
        $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
        $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -DontStopOnIdleEnd

        # Create the event trigger (monitoring for rdp_svc user)
        $CIMTriggerClass = Get-CimClass -ClassName MSFT_TaskEventTrigger -Namespace Root/Microsoft/Windows/TaskScheduler:MSFT_TaskEventTrigger
        $trigger = New-CimInstance -CimClass $CIMTriggerClass -ClientOnly
        $trigger.Subscription = @"
<QueryList>
  <Query Id="0" Path="Security">
    <Select Path="Security">
      *[System[EventID=4662] 
        and 
        EventData[Data[@Name='ObjectName'] = '%{0305ae0b-f2b1-45cd-a76a-6985033a87ba}']
        and 
        EventData[Data[@Name='AccessMask'] = '0x20000']
      ]
    </Select>
  </Query>
</QueryList>

"@
        $trigger.Enabled = $true

        # Register the task
        $task = New-ScheduledTask -Action $action -Principal $principal -Settings $settings -Trigger $trigger
        Register-ScheduledTask -TaskName $taskName -InputObject $task -Force

        auditpol /set /subcategory:”Directory Service Access” /Success:Enable
        
        Write-Verbose "Enum monitoring enabled for user $username"
    }
    else {        
        # Disable the AD account
        Disable-ADAccount -Identity $username

        # Remove scheduled task if it exists
        $taskExists = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
        if ($taskExists) {
            Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
            auditpol /set /subcategory:”Directory Service Access” /Success:Enable

            Write-Verbose "Removed Enum monitoring task: $taskName"
        }
    }
}

function Get-EnumHoneyToken {
    # Update honeytoken account name to match your environment.
    $user = Get-ADUser -Identity "enum_svc" -Properties Enabled
    if ($user.Enabled) { 
        return 1
    } else {
        return 0
    }
}