$Work = "C:\Practice07"
$Database = "pm07_v19_fail"
$Stamp = Get-Date -Format "yyyyMMdd_HHmmss"
$LogFile = Join-Path $Work "run.log"

New-Item -ItemType Directory -Path (Join-Path $Work "backups") -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $Work "out") -Force | Out-Null

function Write-Log {
    param([string]$Level, [string]$Message)
    $line = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') [$Level] $Message"
    Add-Content -Path $LogFile -Value $line
}

function Invoke-Db {
    param([string]$Query)
    $res = & "C:\Program Files\Microsoft SQL Server\Client SDK\ODBC\180\Tools\Binn\SQLCMD.EXE" -S localhost -E -C -d $Database -Q $Query 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Ошибка SQLCMD (код $LASTEXITCODE): $res"
    }
    return $res
}

function Invoke-Task {
    $File = Join-Path $Work "backups\$($Database)_log_$Stamp.trn"
    Invoke-Db @"
SELECT name,recovery_model_desc,log_reuse_wait_desc FROM sys.databases WHERE name=DB_NAME();
DBCC SQLPERF(LOGSPACE);
IF DATABASEPROPERTYEX(DB_NAME(),'Recovery')='SIMPLE'
CHECKPOINT;
ELSE
BACKUP LOG [$Database] TO DISK=N'$File' WITH INIT,CHECKSUM;
DBCC SQLPERF(LOGSPACE);
"@ | Set-Content -LiteralPath (Join-Path $Work 'out\transaction-log.txt') -Encoding UTF8
    Write-Log INFO 'log measurement and permitted reuse action completed'
}

Write-Log INFO 'Start manual task'
Invoke-Task
