{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  python3,
  installFonts,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "nordwand-mono";
  version = "2.0.0";

  outputs = [
    "out"
    "webfont"
  ];

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "tywr";
    repo = "Nordwand-Mono";
    tag = finalAttrs.version;
    hash = "sha256-EWPVM3zNc8iQpaJi8Usz9/a4GWYVueauvb2S8+Mb0CA=";
  };

  nativeBuildInputs = [
    # Only what the font generator imports; upstream's other dependencies
    # are for rendering the samples and documentation.
    (python3.withPackages (ps: [
      ps.booleanoperations
      ps.brotli
      ps.fonttools
      ps.numpy
      ps.skia-pathops
      ps.ttfautohint-py
      ps.ufolib2
    ]))
    installFonts
  ];

  # The makefile runs everything through uv. Remove it so that the default
  # installPhase doesn't use it, and call the generator directly.
  postPatch = ''
    rm makefile
  '';

  buildPhase = ''
    runHook preBuild

    PYTHONPATH=src python3 -m nordwand_mono.generate_font \
      --jobs "$NIX_BUILD_CORES" \
      --font-version ${finalAttrs.version} \
      --ttf \
      --web-font

    runHook postBuild
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Compact neo-grotesque monospaced typeface designed for programming";
    homepage = "https://github.com/tywr/Nordwand-Mono";
    changelog = "https://github.com/tywr/Nordwand-Mono/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.ofl;
    maintainers = with lib.maintainers; [ rezadoz ];
    platforms = lib.platforms.all;
  };
})
