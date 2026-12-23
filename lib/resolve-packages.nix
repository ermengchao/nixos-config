{ packages, findModule, mkPackageModule }:

let
  resolvePackage =
    entry:
    let
      package = if builtins.isString entry then { name = entry; } else entry;
      moduleName = package.module or package.name;
      path = if moduleName == null then null else findModule moduleName;
    in
    if path != null then
      path
    else if moduleName != null && package ? module then
      throw "resolvePackages: module '${moduleName}' requested for package '${package.name}' was not found."
    else
      mkPackageModule package.name;
in
map resolvePackage packages
