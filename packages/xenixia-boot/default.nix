# xēnixia boot art
{
  lib,
  stdenvNoCC,
  python3,
  librsvg,
  pngquant,
  makeFontsConf,
  paper-mono,
  cormorant,
  wordFont ? "PP Kyoto, Cormorant, serif",
  extraFonts ? [],
}:
stdenvNoCC.mkDerivation {
  pname = "xenixia-boot";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [./hearth.py ./xenixia.script ./xenixia.plymouth];
  };

  nativeBuildInputs = [python3 librsvg pngquant];

  FONTCONFIG_FILE = makeFontsConf {fontDirectories = [paper-mono cormorant] ++ extraFonts;};
  XENIXIA_WORD_FONT = wordFont;

  buildPhase = ''
    runHook preBuild
    python3 hearth.py --frames frames
    python3 hearth.py --wallpaper limine-wallpaper.svg
    rsvg-convert limine-wallpaper.svg -o limine-wallpaper.png
    for f in frames/*.svg; do
      rsvg-convert "$f" -o "''${f%.svg}.png"
    done
    # shrink the frames ~3x so the initrd stays small (they live in /boot)
    pngquant --quality 85-98 --speed 1 --force --ext .png frames/*.png
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    themeDir=$out/share/plymouth/themes/xenixia
    install -Dm644 -t $themeDir frames/*.png xenixia.script
    substitute xenixia.plymouth $themeDir/xenixia.plymouth --subst-var themeDir
    install -Dm644 limine-wallpaper.png $out/share/xenixia/limine-wallpaper.png
    runHook postInstall
  '';

  meta.platforms = lib.platforms.linux;
}
