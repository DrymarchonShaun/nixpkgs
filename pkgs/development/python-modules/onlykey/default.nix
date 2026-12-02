{
  lib,
  buildPythonPackage,
  fetchPypi,
  setuptools,
  aenum,
  ecdsa,
  hidapi,
  onlykey-solo-python,
  prompt-toolkit,
  pynacl,
  six,
  nix-update-script,
}:

buildPythonPackage (finalAttrs: {
  pname = "onlykey";
  version = "1.3.1";
  pyproject = true;

  src = fetchPypi {
    pname = "onlykey";
    inherit (finalAttrs) version;
    hash = "sha256-d11gAq0da3ABpFbJWb9RxWtZxy95tCkX6JcyZcKKje4=";
  };

  build-system = [
    setuptools
  ];

  pythonRemoveDeps = [
    "Cython" # don't know why cython is listed as a runtime dependency, let's just remove it
  ];

  dependencies = [
    aenum
    ecdsa
    hidapi
    onlykey-solo-python
    prompt-toolkit
    pynacl
    six
  ];

  pythonImportsCheck = [
    "onlykey"
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "OnlyKey client and command-line tool";
    homepage = "https://github.com/trustcrypto/python-onlykey";
    license = lib.licenses.mit;
    mainProgram = "onlykey-cli";
    maintainers = [ lib.maintainers.ranfdev ];
  };
})
