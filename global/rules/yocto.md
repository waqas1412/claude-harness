---
paths:
  - "**/*.bb"
  - "**/*.bbappend"
  - "**/*.bbclass"
  - "**/*.inc"
  - "**/conf/layer.conf"
  - "**/conf/local.conf*"
  - "**/conf/machine/*.conf"
  - "**/conf/distro/*.conf"
---
# Yocto Project and BitBake (Dunfell 3.1 / BitBake 1.46; Honister 3.4 and Kirkstone 4.0 / BitBake 2.0)

- Gate override syntax by release: Honister 3.4 and later (Kirkstone 4.0) use `:append`, `:prepend`, `:remove`
  and `VAR:${MACHINE}`; Dunfell 3.1 uses `_append`, `_prepend` and `VAR_${MACHINE}` (Yocto 3.4 migration guide;
  BitBake 1.46 manual).
- Trap: don't mix `:` and `_` override forms in one layer. Whether a Dunfell build reads `:append` depends on
  its exact BitBake version, so check the layer's real release and BitBake before using the `:` form there.
- Migrate old underscore overrides with `<oe-core>/scripts/contrib/convert-overrides.py <layerdir>` (Yocto 3.4
  migration guide).
- Don't combine `+=` with `:append`; `+=` inserts a space and the docs say it is never necessary to mix them
  (BitBake 2.0 metadata manual).
- In Dunfell, `_append` adds no space, so write the leading space yourself (BitBake 1.46 metadata manual).
- Use `.=` only when you want to concatenate with no separator (BitBake 2.0 metadata manual).
- Use `=` for deferred expansion; use `:=` to expand a value at parse time (BitBake 2.0 metadata manual).
- Use `?=` to set a value only when it is unset; use `??=` for a weak default that any other assignment overrides
  (BitBake 2.0 metadata manual).
- Pin `SRCREV` to a full commit hash in release recipes; `AUTOREV` always takes the latest commit in the repository
  (Yocto 4.0 variables, AUTOREV).
- When you use `AUTOREV`, put `${SRCPV}` in `PV`, or the package version stays the same as the source changes
  (Yocto 4.0 variables, AUTOREV).
- Set `LIC_FILES_CHKSUM` on every recipe unless `LICENSE` is `CLOSED` (Yocto 4.0 variables, LIC_FILES_CHKSUM).
- Set `LAYERSERIES_COMPAT` in every `layer.conf` for each release you build; leaving it unset only produces a
  warning (Yocto 4.0 variables, LAYERSERIES_COMPAT).
- Trap: a `LAYERDEPENDS` version mismatch is a build error, because version numbers must match exactly (Yocto 4.0
  variables, LAYERDEPENDS).
- Bump `PR` only when the same `PV` needs a new revision; the default is `r0` (Yocto 4.0 variables, PR).
- Let `PV` come from the recipe filename unless you must override it (Yocto 4.0 variables, PV).
- Put build-time needs in `DEPENDS` and runtime package needs in `RDEPENDS`; `DEPENDS` does not create runtime
  dependencies (Yocto 4.0 variables, DEPENDS and RDEPENDS).
- Change an upstream recipe only through a `.bbappend` in your own layer, never by editing the upstream layer in place
  (Yocto 4.0 variables, FILESEXTRAPATHS).
- Extend a recipe's file search path with `FILESEXTRAPATHS` in a `.bbappend`, prepending your paths and assigning
  with `:=` (Yocto 4.0 variables, FILESEXTRAPATHS).
- Install into `${D}` and build paths from variables: `${D}${bindir}`, `${D}${sysconfdir}`; `D` is
  `${WORKDIR}/image`, `bindir` is `${exec_prefix}/bin` (poky kirkstone meta/conf/bitbake.conf).
- Enable a unit with `inherit systemd` and set `SYSTEMD_SERVICE`, `SYSTEMD_AUTO_ENABLE` (default `enable`) and
  `SYSTEMD_PACKAGES` (default `${PN}`) (poky kirkstone meta/classes/systemd.bbclass).
- Trap: the systemd class loads even when `systemd` is not in `DISTRO_FEATURES`, so don't assume `inherit systemd`
  is a no-op there (poky kirkstone meta/classes/systemd.bbclass).
- Create accounts only with `inherit useradd`, and set `USERADD_PACKAGES` plus `USERADD_PARAM` or `GROUPADD_PARAM`;
  the class fails the build without them (poky kirkstone meta/classes/useradd.bbclass).
- Trap: `useradd` accounts are created by package install scripts at install time, not baked into a static passwd
  file, so don't rely on file-level account entries (poky kirkstone meta/classes/useradd.bbclass).
- Install Mender state scripts with `inherit mender-state-scripts`, into `${D}${sysconfdir}/mender/scripts/`
  (meta-mender-core/classes/mender-state-scripts.bbclass, upstream mendersoftware/meta-mender).
- Name Mender state scripts with the `Idle`, `Sync`, `Download` or `Artifact` prefix; the class calls `bbfatal` on any
  other name (meta-mender-core/classes/mender-state-scripts.bbclass).
- Set `BB_NUMBER_THREADS` in `local.conf` only; it is a global build setting, not a recipe variable (Yocto 4.0
  variables, BB_NUMBER_THREADS).
- Don't stamp build dates into outputs; use `SOURCE_DATE_EPOCH` for reproducible timestamps (Yocto 4.0 variables,
  SOURCE_DATE_EPOCH).

Sources: https://docs.yoctoproject.org/migration-guides/migration-3.4.html ;
https://docs.yoctoproject.org/bitbake/1.46/bitbake-user-manual/bitbake-user-manual-metadata.html ;
https://docs.yoctoproject.org/bitbake/2.0/bitbake-user-manual/bitbake-user-manual-metadata.html ;
https://docs.yoctoproject.org/4.0/ref-manual/variables.html (AUTOREV, LIC_FILES_CHKSUM, LAYERSERIES_COMPAT, LAYERDEPENDS,
PR, PV, SRCPV, DEPENDS, RDEPENDS, FILESEXTRAPATHS, BB_NUMBER_THREADS, SOURCE_DATE_EPOCH) ;
https://raw.githubusercontent.com/yoctoproject/poky/kirkstone/meta/conf/bitbake.conf ;
https://raw.githubusercontent.com/yoctoproject/poky/kirkstone/meta/classes/systemd.bbclass ;
https://raw.githubusercontent.com/yoctoproject/poky/kirkstone/meta/classes/useradd.bbclass ;
https://raw.githubusercontent.com/mendersoftware/meta-mender/master/meta-mender-core/classes/mender-state-scripts.bbclass
