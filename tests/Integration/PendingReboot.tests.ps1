BeforeAll {
    $script:projectPath = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
    $script:modulePath = Join-Path -Path $script:projectPath -ChildPath 'source\PendingReboot.psd1'
}

Describe 'Module Manifest Tests' {
    It 'Loads the workspace manifest and exports Test-PendingReboot' {
        $manifest = Test-ModuleManifest -Path $script:modulePath -ErrorAction Stop
        $manifest.ExportedFunctions.Keys | Should -Contain 'Test-PendingReboot'
    }
}

Describe 'PowerShell source validation' {
    It 'Parses every module source file without syntax errors' {
        $sourcePath = Join-Path -Path $script:projectPath -ChildPath 'source'
        $files = Get-ChildItem -Path $sourcePath -Include *.ps1, *.psm1, *.psd1 -Recurse -File
        $files.Count | Should -BeGreaterThan 0

        foreach ($file in $files) {
            $tokens = $null
            $errors = $null
            [System.Management.Automation.Language.Parser]::ParseFile(
                $file.FullName,
                [ref]$tokens,
                [ref]$errors
            ) | Out-Null

            $errors | Should -BeNullOrEmpty -Because $file.FullName
        }
    }
}
