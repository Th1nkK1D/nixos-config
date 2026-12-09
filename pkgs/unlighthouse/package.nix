{
  lib,
  buildNpmPackage,
  fetchurl,
  makeWrapper,
  chromium,
  nix-update-script,
}:

buildNpmPackage (finalAttrs: {
  pname = "unlighthouse";
  version = "0.20.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/unlighthouse/-/unlighthouse-${finalAttrs.version}.tgz";
    hash = "sha256-uI+IFt4uAG2K395ARcRzuTY9qT8QVaJ9o7Hmr2LksTk=";
  };

  postPatch = ''
    cp ${./package-lock.json} package-lock.json
  '';

  npmDepsHash = "sha256-CQsCRcvO7tgL1rhdVrkA+iZdHstGsN34I4ZgpWd827I=";
  npmFlags = [ "--ignore-scripts" ];
  dontNpmBuild = true;

  nativeBuildInputs = [ makeWrapper ];

  postInstall = ''
    wrapProgram $out/bin/unlighthouse \
      --set-default CHROME_PATH ${lib.getExe chromium}
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--generate-lockfile" ]; };

  meta = {
    description = "Scan a whole website with Google Lighthouse for performance, accessibility and SEO";
    homepage = "https://unlighthouse.dev";
    changelog = "https://github.com/harlan-zw/unlighthouse/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = [ lib.maintainers.th1nkk1d ];
    mainProgram = "unlighthouse";
    platforms = [ "x86_64-linux" ];
  };
})
