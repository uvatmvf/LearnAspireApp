Summary

This PR updates OpenAPI-related dependencies and adds helper scripts to assist future OpenAPI package upgrades.

What I changed

- Removed an explicit Microsoft.OpenApi package pin from LearnAspireApp.ApiService.csproj so Microsoft.AspNetCore.OpenApi (10.0.10) controls a compatible transitive Microsoft.OpenApi version.
- Added scripts/update-openapi.ps1 to detect OpenAPI-related packages across projects.
- Added scripts/upgrade-same-major.ps1 to auto-upgrade same-major package versions.
- Updated MessagePack and MessagePack.Annotations in LearnAspireApp.AppHost to 2.5.302 to address advisory warnings.

Why

Upgrading Microsoft.OpenApi to 3.x caused the ASP.NET OpenAPI source generator to produce code that assigns to IOpenApiMediaType.Example, which is read-only in Microsoft.OpenApi 3.x. That produced build errors. To keep the solution building and tests passing while addressing advisories, I reverted the explicit Microsoft.OpenApi pin and let Microsoft.AspNetCore.OpenApi bring the compatible transitive Microsoft.OpenApi (2.x) so the source generator and runtime remain compatible.

Build & tests

- Solution builds successfully (net10.0).
- All tests pass in CI-local execution (1 test in this repo).
- There are remaining advisory warnings: Microsoft.OpenApi 2.0.0 appears transitively via Microsoft.AspNetCore.OpenApi and MessagePack earlier had advisories (MessagePack updated to 2.5.302 in this PR).

Recommended remediation options (priority)

1) Preferred, low-risk: Keep Microsoft.AspNetCore.OpenApi as the authoritative package until a compatible version that depends on Microsoft.OpenApi 3.x is available. Track the upstream Microsoft.AspNetCore.OpenApi release that updates its Microsoft.OpenApi dependency and upgrade when that lands.

2) Medium-risk: If you need Microsoft.OpenApi 3.x now, update/remove the source generator (Microsoft.AspNetCore.OpenApi.SourceGenerators) or update generated code patterns to match Microsoft.OpenApi 3.x (Example property is now read-only). This will require code changes or updating the generator package; generated files may be overwritten by rebuilds.

3) High-risk: Pin Microsoft.OpenApi to 3.x and patch generated code to avoid assigning Example; update any code that uses the changed APIs. This is intrusive and risks regressions.

What I tested and how to reproduce

- git checkout upgrade/openapi-sdk-major
- dotnet restore
- dotnet build
- dotnet test

Files changed (high level)

- LearnAspireApp.ApiService/LearnAspireApp.ApiService.csproj
- LearnAspireApp.AppHost/LearnAspireApp.AppHost.csproj (MessagePack updates)
- scripts/update-openapi.ps1
- scripts/upgrade-same-major.ps1

Notes

- I kept changes minimal and focused on preserving a working build and tests while surfacing advisories for maintainers to decide on the higher-risk migrations.

Please review and advise whether you'd like me to attempt the higher-risk migration to Microsoft.OpenApi 3.x (I can try updating the source generator or patching generated code) or whether you prefer tracking upstream Microsoft.AspNetCore.OpenApi and upgrading later.
