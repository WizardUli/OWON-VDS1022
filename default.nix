{
  pkgs ? import <nixpkgs> { },
}:

let
  jre = pkgs.jdk17;
  inherit (pkgs) stdenv;
  arch = if stdenv.system == "x86_64-linux" then "amd64" else throw "${stdenv.system} not supported";
in

pkgs.stdenv.mkDerivation (finalAttrs: {
  pname = "owon-vds-tiny";
  version = "${builtins.readFile ./version.txt}";

  src = ./.;

  nativeBuildInputs = with pkgs; [
    autoPatchelfHook
    makeWrapper
  ];

  propagatedBuildInputs = with pkgs; [
    udev
    libusb1
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,fwr,lib,share/java,share/fwr}

    install -t $out/share/fwr fwr/*
    install -t $out/share/java lib/*.jar
    install -t $out/lib lib/linux/${arch}/*

    classpath=$(find $out/share/java -name "*.jar" -printf ":%h/%f")

    makeWrapper ${jre}/bin/java $out/bin/owon-tiny-vds \
      --prefix LD_LIBRARY_PATH : "$out/lib" \
      --set _JAVA_AWT_WM_NONREPARENTING 1 \
      --add-flags "-cp ''${classpath#:} com.owon.vds.tiny.Main"

    runHook postInstall
  '';

  dontStrip = true;
})
