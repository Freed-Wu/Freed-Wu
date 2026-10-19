---luarocks config.
-- luacheck: ignore 111 113
---@diagnostic disable: undefined-global
local os_getenv = os_getenv or
    function(varname)
        return require "os".getenv(varname)
    end
local home = home or os_getenv("HOME") or '.'
---@diagnostic disable: lowercase-global
rocks_trees = {
    { name = "user", root = home .. "/.local" },
    {
        name = "system",
        root = os_getenv("PREFIX") or
            os_getenv("MINGW_PREFIX") or os_getenv("NIX_PATH") and
            "/run/current-system/sw" or "/usr"
    }
}
-- https://github.com/luarocks/luarocks/pull/1945
local_by_default = true
rocks_servers = {
    "https://lux.lumen-labs.org/lux-treesitter-binaries/",
    "https://lumen-oss.github.io/rocks-binaries/",
    "https://luarocks.org/",
}
if os_getenv("NIXPKGS_CONFIG") == "/etc/nix/nixpkgs-config.nix" then
    external_deps_dirs = { "/run/current-system/sw", home .. "/.local/state/nix/profile" }
else
    external_deps_dirs = { os_getenv("PREFIX") or "/usr" }
end
if os_getenv("CMAKE_GENERATOR") then
    cmake_generator = os_getenv("CMAKE_GENERATOR")
end
variables = {
    BUNZIP2 = "7z -y x",
    UNZIP = "7z -y x",
    ZIP = "7z -tzip -y a",
    -- termux miss CXX
    CXX = "g++",
    -- gcc is clang on termux
    LD = "g++",
}
