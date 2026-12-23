local pkg = require("@repo/pkg")

-- `lute run build` stamps the commit this binary compiles from into this file
-- and restores it afterwards, so a checkout reports "dev".
return {
	version = pkg.package.version,
	commit = "dev",
}
