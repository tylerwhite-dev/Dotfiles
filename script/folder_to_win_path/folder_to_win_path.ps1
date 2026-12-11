[Environment]::SetEnvironmentVariable(
    "Path",
    ([Environment]::GetEnvironmentVariable("Path", "User") + ";" + $PWD.Path),
    "User"
)
