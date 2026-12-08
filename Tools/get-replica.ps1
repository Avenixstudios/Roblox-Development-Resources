# Fetches Replica (MadStudioRoblox/Replica, Apache-2.0) at a pinned commit into Scripts/vendor/Replica,
# checking every file's SHA-256. Replica has no wally.toml, so this replaces a package install.
# Usage: .\Tools\get-replica.ps1
$ErrorActionPreference = 'Stop'
$commit = '9cae236aee840b1f436b6b1a63c76f4384e285b7' # 2025-08-07
$base = "https://raw.githubusercontent.com/MadStudioRoblox/Replica/$commit"
$dest = Join-Path $PSScriptRoot '..\Scripts\vendor\Replica'

# source path in the repo -> path under vendor/Replica, SHA-256
$files = @(
    @('LICENSE', 'LICENSE', 'C71D239DF91726FC519C6EB72D318EC65820627232B2F796219E87DCF35D0AB4'),
    @('src/ReplicatedStorage/ReplicaClient.luau', 'ReplicatedStorage/ReplicaClient.luau', '072548ABD6345D41D4A37AAE8A2B014606842D0109148D0F523E62F2AE0CFEFE'),
    @('src/ReplicatedStorage/ReplicaShared/Maid.luau', 'ReplicatedStorage/ReplicaShared/Maid.luau', '5136454BD4D46CBD521B9DEAD5D869990EFE8EA5FF840A40CB682B6B15B0A699'),
    @('src/ReplicatedStorage/ReplicaShared/RateLimit.luau', 'ReplicatedStorage/ReplicaShared/RateLimit.luau', 'BE5FBA7C0442F702B2F911A0361633BD27BA49F77C1D5DCDF74DE003E90962BC'),
    @('src/ReplicatedStorage/ReplicaShared/Remote.luau', 'ReplicatedStorage/ReplicaShared/Remote.luau', '67DF17DA285E8E7E167377D6D6C1603CC524A965079A03CCD6978954E567F8F3'),
    @('src/ReplicatedStorage/ReplicaShared/Signal.luau', 'ReplicatedStorage/ReplicaShared/Signal.luau', '9C174D8607639BBC45FD697CA09E44A2BC8203886F434401D6A593C81F54161A'),
    @('src/ServerScriptService/ReplicaServer.luau', 'ServerScriptService/ReplicaServer.luau', '1DBEE69B9FE26562E4BEAC3D097FBD9489CE3F07E639D7DD6CC8E5097D59372B')
)

foreach ($f in $files) {
    $out = Join-Path $dest $f[1]
    New-Item -ItemType Directory -Force (Split-Path $out) | Out-Null
    curl.exe -sSfL -o $out "$base/$($f[0])"
    if ($LASTEXITCODE -ne 0) { throw "download failed: $($f[0])" }
    $hash = (Get-FileHash $out -Algorithm SHA256).Hash
    if ($hash -ne $f[2]) {
        Remove-Item $out
        throw "SHA-256 mismatch for $($f[0]): got $hash"
    }
    Write-Host "OK $($f[1])"
}
Write-Host "Replica $($commit.Substring(0, 7)) is in $((Resolve-Path $dest).Path)"
