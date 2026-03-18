# Unity Project Setup

This repository contains a PowerShell script for generating structured folder hierarchies for Unity projects. It is designed to enforce clean code architecture and optimize compile times.

## Features

- **Architectural Options**: Supports both Modular (Feature-Based) and Traditional folder architectures.
- **Pipeline Configurations**: Configures folders based on the selected render pipeline (URP, HDRP, or Built-in).
- **Git Compatibility**: Automatically generates `.keep` files in empty directories to ensure they are tracked by version control.
- **Assembly Definitions**: Automatically generates `.asmdef` files when using the Modular architecture.

## Usage

Execute the script in a PowerShell environment within the root directory of your Unity project. 

```powershell
.\Create-Project-Folders.ps1
```

If run without arguments, the script will prompt you for the required architectural and pipeline settings.

### Parameters

You can bypass the interactive prompts by passing parameters directly:

- `Pipeline` (string): Specifies the render pipeline. Valid options: `URP`, `HDRP`, `None` (for Built-in).
- `Architecture` (string): Specifies the folder structure. Valid options: `Modular`, `Traditional`.
- `ProjectNamespace` (string): Sets the root namespace for the generated Assembly Definition files. Default is `MyGame`.

Example:

```powershell
.\Create-Project-Folders.ps1 -Pipeline "URP" -Architecture "Modular" -ProjectNamespace "CoreGame"
```

## Architectures

### Modular (Feature-Based)
Best suited for medium to large-scale projects. Isolates features into their own assemblies to reduce compilation times. Creates the following base structure:
- `_Project/Core`
- `_Project/Features`
- `_Project/Scenes`
- `_Project/SharedArt`

### Traditional
Groups assets by their type. Best suited for smaller projects or prototypes. Creates the following base structure:
- `_Project/Animations`
- `_Project/Audio`
- `_Project/Materials`
- `_Project/Models`
- `_Project/Prefabs`
- `_Project/Scripts`

## Environment Variables

The script reads the `$env:USERNAME` variable to generate a user-specific Sandbox directory (`_Sandbox/[Username]`) for isolated testing.

---

<div align="center">
<img src="./Untitled3.png" alt="Untitled3" width="100"/>
  <br>
  <b>A ChrisChris Experience</b>
</div>