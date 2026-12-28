# Build flashable Magisk module zip
$ErrorActionPreference = "Stop"
$outZip = "charoite_fixes_module_v3.zip"
Write-Host "Packaging $outZip..." -ForegroundColor Cyan

if (Test-Path $outZip) {
    Remove-Item $outZip -Force
}

tar -a -cf $outZip module.prop customize.sh post-fs-data.sh service.sh sepolicy.rule system.prop META-INF system
Write-Host "Done! Output: $outZip ($((Get-Item $outZip).Length) bytes)" -ForegroundColor Green
