<#
.SYNOPSIS
Generates an advanced Unity project folder structure.

.DESCRIPTION
Supports Traditional and Modular (Feature-Based) architectures.
Automatically generates Git .keep files and Unity .asmdef files to enforce clean code architecture and faster compile times.
#>

[CmdletBinding()]
param (
    [string]$Pipeline = "",
    [string]$Architecture = "",
    [string]$ProjectNamespace = "MyGame"
)

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "  Unity Pro Folder Structure Generator" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# 1. Ask for Architecture
if ([string]::IsNullOrWhiteSpace($Architecture)) {
    Write-Host "`nSelect Architecture:" -ForegroundColor Yellow
    Write-Host "  [1] Modular / Feature-Based (Best for medium/large games. Auto-generates .asmdef files)"
    Write-Host "  [2] Traditional (Grouped by Asset Type. Best for prototypes)"
    $archChoice = Read-Host "Enter choice (1 or 2)"
    $Architecture = if ($archChoice -eq "2") { "Traditional" } else { "Modular" }
}

# 2. Ask for Pipeline
if ([string]::IsNullOrWhiteSpace($Pipeline)) {
    Write-Host "`nSelect Render Pipeline:" -ForegroundColor Yellow
    Write-Host "  [1] URP"
    Write-Host "  [2] HDRP"
    Write-Host "  [3] Built-in (Standard)"
    $pipeChoice = Read-Host "Enter choice (1, 2, or 3)"
    $Pipeline = switch ($pipeChoice) { "2" { "HDRP" }; "3" { "None" }; Default { "URP" } }
}

$basePath = ".\Assets"
$userName = $env:USERNAME
$folders = @()

# ---------------------------------------------------------
# DEFINE FOLDERS
# ---------------------------------------------------------

if ($Architecture -eq "Modular") {
    $folders += @(
        "_Project",
        "_Project/Core",
        "_Project/Core/Runtime",
        "_Project/Core/Editor",
        "_Project/Features",
        "_Project/Features/Player/Runtime",
        "_Project/Features/Gameplay/Runtime",
        "_Project/Features/UI/Runtime",
        "_Project/Scenes",
        "_Project/SharedArt",
        "_Project/SharedArt/Audio",
        "_Project/SharedArt/Materials",
        "_Project/SharedArt/Models",
        "_Project/SharedArt/Textures"
    )
} 
else {
    $folders += @(
        "_Project", "_Project/Animations", "_Project/Audio", "_Project/Materials",
        "_Project/Models", "_Project/Prefabs", "_Project/Scenes", "_Project/Scripts",
        "_Project/Scripts/Editor", "_Project/Scripts/Runtime", "_Project/Textures"
    )
}

# Pipeline Specifics
$folders += @("_Project/Settings", "_Project/Rendering", "_Project/Rendering/Shaders")

if ($Pipeline -eq "HDRP") {
    $folders += @("_Project/Rendering/CustomPasses", "_Project/Rendering/Volumes", "_Project/Settings/RenderProfiles")
}
elseif ($Pipeline -eq "URP") {
    $folders += @("_Project/Rendering/RendererFeatures", "_Project/Rendering/Volumes", "_Project/Settings/RenderProfiles")
}

$folders += @("_Sandbox", "_Sandbox/$userName", "_ThirdParty")

# ---------------------------------------------------------
# HELPER: Generate .asmdef File
# ---------------------------------------------------------
function Create-AsmDef ($FolderPath, $Name, $IsEditor) {
    $asmPath = Join-Path $FolderPath "$Name.asmdef"
    if (-not (Test-Path $asmPath)) {
        $platforms = if ($IsEditor) { '"Editor"' } else { "" }
        $asmContent = @"
{
    "name": "$Name",
    "rootNamespace": "$Name",
    "references": [],
    "includePlatforms": [$platforms],
    "excludePlatforms": [],
    "allowUnsafeCode": false,
    "overrideReferences": false,
    "precompiledReferences": [],
    "autoReferenced": true,
    "defineConstraints": [],
    "versionDefines": [],
    "noEngineReferences": false
}
"@
        Set-Content -Path $asmPath -Value $asmContent -Encoding UTF8
        Write-Host "    -> Generated .asmdef: $Name" -ForegroundColor DarkYellow
    }
}

# ---------------------------------------------------------
# EXECUTION
# ---------------------------------------------------------
Write-Host "`nCreating Directories and Files..." -ForegroundColor Cyan

foreach ($folder in $folders) {
    $fullPath = Join-Path -Path $basePath -ChildPath $folder
    
    # 1. Create Folder
    if (-not (Test-Path $fullPath)) {
        New-Item -ItemType Directory -Path $fullPath -ErrorAction SilentlyContinue | Out-Null
        Write-Host "  [CREATED] $folder" -ForegroundColor Green
    }
    else {
        Write-Host "  [EXISTS]  $folder" -ForegroundColor DarkGray
    }

    # 2. Create Git .keep file (fixes Unity .meta file Git warnings)
    $keepPath = Join-Path $fullPath ".keep"
    if (-not (Test-Path $keepPath)) {
        New-Item -ItemType File -Path $keepPath -ErrorAction SilentlyContinue | Out-Null
    }

    # 3. Create Assembly Definitions (Modular Architecture only)
    if ($Architecture -eq "Modular") {
        # Core Assemblies
        if ($folder -eq "_Project/Core/Runtime") {
            Create-AsmDef $fullPath "$ProjectNamespace.Core" $false
        }
        if ($folder -eq "_Project/Core/Editor") {
            Create-AsmDef $fullPath "$ProjectNamespace.Core.Editor" $true
        }
        
        # Feature Assemblies (Dynamically detect feature folders)
        if ($folder -match "_Project/Features/(.+)/Runtime") {
            $featureName = $matches[1]
            Create-AsmDef $fullPath "$ProjectNamespace.Features.$featureName" $false
        }
    }
}

Write-Host "`nGeneration complete!" -ForegroundColor Cyan