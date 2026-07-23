$ErrorActionPreference = 'Stop'
$projects = Get-ChildItem -Path . -Recurse -Filter *.csproj -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
$changes = @()
foreach ($proj in $projects) {
  Write-Output "Checking project: $proj"
  $out = dotnet list "$proj" package --outdated 2>&1
  foreach ($line in $out) {
	if ($line -match '^\s*>\s*(\S+)\s+(\S+)\s+(\S+)\s+(\S+)') {
	  $pkg = $matches[1]
	  $requested = $matches[2]
	  $resolved = $matches[3]
	  $latest = $matches[4]
	  # extract major versions
	  $resolvedMajor = ($resolved -split '\.')[0]
	  $latestMajor = ($latest -split '\.')[0]
	  if ($resolved -ne $latest -and $resolvedMajor -eq $latestMajor) {
		Write-Output "  Will update $pkg from $resolved to $latest in $proj"
		$changes += [PSCustomObject]@{ Project = $proj; Package = $pkg; From = $resolved; To = $latest }
	  }
	}
  }
}
if ($changes.Count -eq 0) { Write-Output "No same-major updates found."; exit 0 }
foreach ($c in $changes) {
  Write-Output "Updating $($c.Package) in $($c.Project) to $($c.To)"
  dotnet add "$($c.Project)" package $($c.Package) --version $($c.To) 2>&1 | Write-Output
}
Write-Output "UPGRADE_STEP_COMPLETE"
