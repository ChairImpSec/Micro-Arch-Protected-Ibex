{ pkgs ? import <nixos> { }
, extraPkgs ? [ ]
, envName ? "synopsys-env"
}:

(pkgs.buildFHSEnv {
  name = envName;
  targetPkgs = pkgs: with pkgs; let

  in
  [
    bash
    stdenv.cc.cc
    xorg.libXft
    xorg.libX11
    xorg.libXext
    xorg.libXrender
    xorg.libXrandr
    xorg.libXi
    xorg.libXtst
    xorg.libXScrnSaver
    xorg.libSM
    xorg.libICE
    xorg.libXcomposite
    xorg.libXau
    krb5Full
    libuuid
    fontconfig
    freetype
    zlib
    ncurses5
    expat
    lsb-release
    sqlite
    libGL
    libpulseaudio
    glib
    graphite2
    libpng
    libjpeg
    xorg.libXp
    xorg.libXmu
    xorg.libXt
    libnsl
  ] ++ extraPkgs;
  multiPkgs = ps: [];
  profile = ''
    source <DesignCompiler>/2024-25/scripts/SYN_2024.09-SP2_RHELx86.sh
    export SNPSLMD_LICENSE_FILE=27000@idefix.ies.e-technik.tu-darmstadt.de
    export LM_LICENSE_FILE=27000@idefix.ies.e-technik.tu-darmstadt.de
    export LD_LIBRARY_PATH="${pkgs.lib.makeLibraryPath (with pkgs; ([stdenv.cc.cc xorg.libXft xorg.libX11 xorg.libXext xorg.libXrender xorg.libXrandr xorg.libXi xorg.libXtst xorg.libXScrnSaver xorg.libSM xorg.libICE xorg.libXcomposite xorg.libXau krb5Full libuuid fontconfig freetype zlib ncurses5 expat lsb-release sqlite libGL libpulseaudio glib graphite2] ++ extraPkgs))}:$LD_LIBRARY_PATH"
  '';
  multiArch = true;
}).env
