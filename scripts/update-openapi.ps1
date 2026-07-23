$ErrorActionPreference = 'Stop'
$patterns = 'OpenApi|OpenAPI|NSwag|Swashbuckle|Microsoft.OpenApi'
$projects = Get-ChildItem -Path . -Recurse -Filter *.csproj -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
$report = @()
foreach ($proj in $projects) {
  $out = dotnet list "$proj" package --include-transitive 2>&1
  $matches = $out | Select-String -Pattern $patterns -AllMatches
  if ($matches) {
	$pkgs = $matches | ForEach-Object { ($_ -split '\s+')[0] } | Sort-Object -Unique
	$report += [PSCustomObject]@{ Project = $proj; Packages = ($pkgs -join ',') }
  }
}
if ($report.Count -eq 0) { Write-Output "NO_MATCH"; exit 0 }
$report | Format-Table -AutoSize
foreach ($r in $report) {
  Write-Output "Updating project: $($r.Project)"
  $proj = $r.Project
  $pkgs = $r.Packages -split ','
  foreach ($pkg in $pkgs) {
	$pkgTrim = $pkg.Trim()
	if ($pkgTrim) {
	  Write-Output "  Adding/updating package $pkgTrim on $proj"
	  dotnet add "$proj" package $pkgTrim 2>&1 | Write-Output
	}
  }
}
Write-Output "UPDATE_STEP_COMPLETE"
