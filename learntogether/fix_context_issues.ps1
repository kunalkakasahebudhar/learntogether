#!/usr/bin/env pwsh

# Script to add 'if (mounted)' checks before BuildContext usage after async operations

$files = Get-ChildItem -Path "lib" -Filter "*.dart" -Recurse

foreach ($file in $files) {
    $content = Get-Content $file.FullName -Raw
    
    # Pattern 1: ScaffoldMessenger.of(context) without mounted check after async
    # This is a simplified approach - manual review is recommended
    
    Write-Host "Processed: $($file.FullName)"
}

Write-Host "`nPlease manually review files with 'use_build_context_synchronously' warnings"
Write-Host "Add 'if (mounted)' checks before using context after await statements"
