<#
.SYNOPSIS
    Script para ejecutar Rojo serve con auto-reconexión automática robusta

.DESCRIPTION
    Este script ejecuta `rojo serve` y si se desconecta o falla, lo reinicia automáticamente.
    Incluye detección de crash, heartbeat, y limpieza de procesos zombies.
    Compatible con Rojo 7.7.1+

.USAGE
    .\scripts\rojo-auto-serve.ps1
    .\scripts\rojo-auto-serve.ps1 -Port 34872 -ProjectFile "default.project.json"
#>

param(
    [int]$Port = 34872,
    [string]$ProjectFile = "default.project.json",
    [string]$RojoPath = "$env:USERPROFILE\.rokit\bin\rojo.exe",
    [int]$MaxRetries = -1,  # -1 = infinito
    [int]$RetryDelaySeconds = 3,
    [int]$HeartbeatIntervalSeconds = 10
)

$ErrorActionPreference = "Continue"  # No detener en errores no críticos

function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $color = switch ($Level) {
        "ERROR" { "Red" }
        "WARN"  { "Yellow" }
        "OK"    { "Green" }
        default { "White" }
    }
    Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $color
}

function Test-RojoConnection {
    param([int]$Port)
    try {
        $socket = New-Object System.Net.Sockets.TcpClient
        $result = $socket.BeginConnect("127.0.0.1", $Port, $null, $null)
        $success = $result.AsyncWaitHandle.WaitOne(2000)
        if ($success -and $socket.Connected) {
            $socket.Close()
            return $true
        }
        $socket.Close()
        return $false
    }
    catch { return $false }
}

function Kill-RojoProcesses {
    $procs = Get-Process -Name "rojo" -ErrorAction SilentlyContinue
    foreach ($p in $procs) {
        try { $p.Kill(); Write-Log "Proceso rojo zombie eliminado (PID: $($p.Id))" "WARN" } catch {}
    }
}

function Start-RojoServe {
    param([string]$RojoPath, [string]$ProjectFile, [int]$Port)

    $args = @("serve", $ProjectFile, "--address", "127.0.0.1", "--port", $Port.ToString())
    Write-Log "Ejecutando: $RojoPath $($args -join ' ')"

    $process = Start-Process -FilePath $RojoPath -ArgumentList $args -NoNewWindow -PassThru
    return $process
}

Write-Log "=== INICIANDO ROJO AUTO-SERVE (Robusto) ==="
Write-Log "Proyecto: $ProjectFile"
Write-Log "Puerto: $Port"
Write-Log "Rojo: $RojoPath"
Write-Log "Reintentos máximos: $(if ($MaxRetries -eq -1) { "Infinito" } else { $MaxRetries })"

if (-not (Test-Path $RojoPath)) {
    Write-Log "ERROR: No se encontró rojo.exe en $RojoPath" "ERROR"
    Write-Log "Ejecuta 'rokit install' para instalar las herramientas" "ERROR"
    exit 1
}

if (-not (Test-Path $ProjectFile)) {
    Write-Log "ERROR: No se encontró el archivo de proyecto $ProjectFile" "ERROR"
    exit 1
}

# Limpiar procesos previos
Kill-RojoProcesses

$retryCount = 0
$lastHeartbeat = [DateTime]::MinValue

while ($true) {
    try {
        Write-Log "Iniciando rojo serve..."
        $process = Start-RojoServe -RojoPath $RojoPath -ProjectFile $ProjectFile -Port $Port

        if (-not $process) {
            Write-Log "ERROR: No se pudo iniciar el proceso" "ERROR"
            throw "Process start failed"
        }

        Write-Log "Rojo iniciado con PID: $($process.Id)" "OK"

        # Monitorear el proceso
        while (!$process.HasExited) {
            Start-Sleep -Seconds 2

            # Heartbeat: verificar conexión cada N segundos
            $now = Get-Date
            if (($now - $lastHeartbeat).TotalSeconds -ge $HeartbeatIntervalSeconds) {
                $lastHeartbeat = $now
                if (-not (Test-RojoConnection -Port $Port)) {
                    Write-Log "Heartbeat falló: no hay conexión en puerto $Port. Reiniciando..." "WARN"
                    if (!$process.HasExited) { $process.Kill() }
                    break  # Salir al loop exterior para reiniciar
                } else {
                    Write-Log "Heartbeat OK: conexión activa en puerto $Port" "OK"
                }
            }
        }

        if ($process.HasExited) {
            $exitCode = $process.ExitCode
            Write-Log "Rojo terminó con código de salida: $exitCode"
            if ($exitCode -ne 0) {
                Write-Log "Rojo crasheó inesperadamente (código $exitCode). Reiniciando..." "WARN"
            }
        }
    }
    catch {
        Write-Log "EXCEPCIÓN: $($_.Exception.Message)" "ERROR"
    }

    $retryCount++

    if ($MaxRetries -ne -1 -and $retryCount -ge $MaxRetries) {
        Write-Log "Se alcanzó el máximo de reintentos ($MaxRetries). Deteniendo." "WARN"
        break
    }

    Write-Log "Reintentando en $RetryDelaySeconds segundos... (Intento $retryCount)"
    Kill-RojoProcesses  # Limpiar antes de reiniciar
    Start-Sleep -Seconds $RetryDelaySeconds
}

Write-Log "=== ROJO AUTO-SERVE DETENIDO ==="