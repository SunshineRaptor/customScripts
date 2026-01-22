$RootPath="C:\GenApi"


Function Test-RegistryValue {
    param(
        [Alias("PSPath")]
        [Parameter(Position = 0, Mandatory = $true, ValueFromPipeline = $true, ValueFromPipelineByPropertyName = $true)]
        [String]$Path
        ,
        [Parameter(Position = 1, Mandatory = $true)]
        [String]$Name
        ,
        [Switch]$PassThru
    ) 

    process {
        if (Test-Path $Path) {
            $Key = Get-Item -LiteralPath $Path
            if ($Key.GetValue($Name, $null) -ne $null) {
                if ($PassThru) {
                    Get-ItemProperty $Path $Name
                } else {
                    $true
                }
            } else {
                $false
            }
        } else {
            $false
        }
    }
}


#détermination du type de serveur (inot ou pas inot)
$GedPath="$RootPath\APPLI\DOCUMENT"
if (Test-RegistryValue -Path HKLM:\SOFTWARE\Wow6432Node\GenApi -Name ServeurFichiersCheminPhysiqueAppli){
    $RootPath=((Get-ItemProperty HKLM:\SOFTWARE\Wow6432Node\GenApi).ServeurFichiersCheminPhysiqueAppli)
}
else
{
    write-output "local server is *not* an inot server"
    exit
}
$file = "$RootPath\APPLI\GUPDATE\paramgu.ini"
$fileexist = [System.IO.File]::Exists($file)
if (!$fileexist) {
    write-output "local server is *not* an inot server"
    exit
}

$numeroicare=""

#récupération du numeroicare
$filecontent = get-content $file
$regex = 'Numero=(\d+)'

foreach ($line in $filecontent) { 
    if($line -match 'Numero='){
		$match = $line | select-string -Pattern $regex
		$numeroicare = $match.Matches[0].Groups[1].Value
	}
}

if ([string]::IsNullOrEmpty($numeroicare)) {
    Write-Output "cannot get numeroicare from paramgu.ini"
    exit
}

#test s'il y a un shared folder qui s'apelle iNot.San
$a = get-WmiObject -class Win32_Share -filter 'Name="iNot.San"' -ErrorAction SilentlyContinue
if ( -not $a) {
	write-output "inot.San is not shared, it's not an active server"
	exit
}


if (Test-Path 'env:GENAPI_SERVERMODE') {
	$mode=$Env:GENAPI_SERVERMODE
	if ($mode -ne "PRODUCTION") {
		write-output "this inot server is not set as production server ($mode), exiting"
		exit
	}
	else {
		Write-Output "this is a production inot server"
	}
}
else {
	Write-Output "this inot server is not set as production server (env var GENAPI_SERVERMODE unknown), exiting"
	exit
}
