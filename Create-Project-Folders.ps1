<#
.SYNOPSIS
Generates a Unity project folder structure.

.DESCRIPTION
Supports both Traditional (Asset-Type) and Feature-Sliced architectures.
Also configures specific rendering and settings folders based on the chosen pipeline (URP or HDRP).

.INSTRUCTIONS
1. Save this file as "Create-Project-Folders.ps1" in your Unity project's root folder.
2. Open a PowerShell terminal in that folder.
3. Run the script by typing: .\Create-Project-Folders.ps1
#>

[CmdletBinding()]
param (
    [string]$Pipeline = "",
    [string]$Architecture = ""
)

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "  Unity Folder Structure Generator" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# 1. Ask for Architecture if not provided
if ([string]::IsNullOrWhiteSpace($Architecture)) {
    Write-Host "`nSelect Project Architecture:" -ForegroundColor Yellow
    Write-Host "  [1] Feature-Sliced (Modern: Grouped by Game Feature/Domain)"
    Write-Host "  [2] Traditional (Classic: Grouped by Asset Type)"
    $archChoice = Read-Host "Enter choice (1 or 2)"
    
    switch ($archChoice) {
        "1" { $Architecture = "FeatureSliced" }
        "2" { $Architecture = "Traditional" }
        Default { 
            Write-Host "Invalid choice. Defaulting to Feature-Sliced." -ForegroundColor DarkYellow
            $Architecture = "FeatureSliced" 
        }
    }
}

# 2. Ask for Render Pipeline if not provided
if ([string]::IsNullOrWhiteSpace($Pipeline)) {
    Write-Host "`nSelect Render Pipeline:" -ForegroundColor Yellow
    Write-Host "  [1] URP (Universal Render Pipeline)"
    Write-Host "  [2] HDRP (High Definition Render Pipeline)"
    Write-Host "  [3] None / Built-in Standard"
    $pipeChoice = Read-Host "Enter choice (1, 2, or 3)"
    
    switch ($pipeChoice) {
        "1" { $Pipeline = "URP" }
        "2" { $Pipeline = "HDRP" }
        "3" { $Pipeline = "None" }
        Default { 
            Write-Host "Invalid choice. Defaulting to None." -ForegroundColor DarkYellow
            $Pipeline = "None" 
        }
    }
}

Write-Host "`nGenerating $Architecture structure for $Pipeline pipeline..." -ForegroundColor Green

$basePath = ".\Assets"
$userName = $env:USERNAME # Automatically gets your Windows username
$folders = @()

# ---------------------------------------------------------
# CORE ARCHITECTURE FOLDERS
# ---------------------------------------------------------

if ($Architecture -eq "FeatureSliced") {
    # Feature-Sliced Design
    $folders += @(
        "_Project",
        "_Project/Core",                     # Core systems, Bootstrapping, App State
        "_Project/Core/Managers",
        "_Project/Core/Utilities",
        "_Project/Core/Extensions",
        "_Project/Features",                 # Feature Slices live here
        "_Project/Features/Player",          # Example Feature 1
        "_Project/Features/Player/Scripts",
        "_Project/Features/Player/Prefabs",
        "_Project/Features/Combat",          # Example Feature 2
        "_Project/Features/Combat/Scripts",
        "_Project/Features/Combat/Prefabs",
        "_Project/Features/UI",              # Example Feature 3
        "_Project/Scenes",
        "_Project/Scenes/Core",
        "_Project/Scenes/Levels",
        "_Project/SharedArt",                # Art shared across multiple features
        "_Project/SharedArt/Audio",
        "_Project/SharedArt/Audio/Music",
        "_Project/SharedArt/Audio/SFX",
        "_Project/SharedArt/Materials",
        "_Project/SharedArt/Models",
        "_Project/SharedArt/Textures"
    )
} 
else {
    # Traditional Design
    $folders += @(
        "_Project",
        "_Project/Animations",
        "_Project/Animations/Clips",
        "_Project/Animations/Controllers",
        "_Project/Audio",
        "_Project/Audio/Music",
        "_Project/Audio/SFX",
        "_Project/Materials",
        "_Project/Materials/Decals",
        "_Project/Materials/Surfaces",
        "_Project/Models",
        "_Project/Models/Characters",
        "_Project/Models/Environment",
        "_Project/Prefabs",
        "_Project/Prefabs/Characters",
        "_Project/Prefabs/Environment",
        "_Project/Scenes",
        "_Project/Scenes/Levels",
        "_Project/Scenes/System",
        "_Project/Scripts",
        "_Project/Scripts/Core",
        "_Project/Scripts/Editor",
        "_Project/Scripts/Runtime",
        "_Project/Textures",
        "_Project/Textures/Characters",
        "_Project/Textures/Environment",
        "_Project/Textures/UI"
    )
}

# ---------------------------------------------------------
# RENDER PIPELINE SPECIFIC FOLDERS
# ---------------------------------------------------------

# Base Settings & Rendering folders
$folders += @(
    "_Project/Settings",
    "_Project/Settings/Inputs",
    "_Project/Rendering",
    "_Project/Rendering/RenderTextures",
    "_Project/Rendering/Shaders",
    "_Project/Rendering/Shaders/Graphs",
    "_Project/Rendering/Shaders/Includes"
)

if ($Pipeline -eq "HDRP") {
    $folders += @(
        "_Project/Rendering/CustomPasses",    # HDRP specific Custom Passes
        "_Project/Rendering/Volumes",         # Local/Global Volume Profiles
        "_Project/Settings/RenderProfiles"    # HDRP Assets
    )
} 
elseif ($Pipeline -eq "URP") {
    $folders += @(
        "_Project/Rendering/RendererFeatures", # URP specific Renderer Features
        "_Project/Rendering/Volumes",          # Local/Global Volume Profiles
        "_Project/Settings/RenderProfiles"     # URP Assets and Forward Renderers
    )
}

# ---------------------------------------------------------
# COMMON / ROOT FOLDERS
# ---------------------------------------------------------
$folders += @(
    "_Sandbox",
    "_Sandbox/$userName",
    "_ThirdParty"
)

# ---------------------------------------------------------
# FOLDER CREATION EXECUTION
# ---------------------------------------------------------

Write-Host "`nCreating Directories..." -ForegroundColor Cyan

foreach ($folder in $folders) {
    $fullPath = Join-Path -Path $basePath -ChildPath $folder
    
    if (-not (Test-Path $fullPath)) {
        try {
            New-Item -ItemType Directory -Path $fullPath -ErrorAction Stop | Out-Null
            Write-Host "  [CREATED] $folder" -ForegroundColor Green
        }
        catch {
            Write-Host "  [ERROR] Failed to create: $folder" -ForegroundColor Red
        }
    }
    else {
        Write-Host "  [EXISTS]  $folder" -ForegroundColor DarkGray
    }
}

Write-Host "`nFolder structure generation complete! ✨" -ForegroundColor Cyan