{
  lib,
  python3Packages,
  fetchPypi,
  nix-update-script,
  _experimental-update-script-combinators,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "onlykey-agent";
  version = "1.1.17";
  pyproject = true;

  src = fetchPypi {
    inherit (finalAttrs) pname version;
    hash = "sha256-aqaIryWdfd56IR1Uz8vLeV2QUK3CgNXjGqPMApn3+HQ=";
  };

  build-system = [ python3Packages.setuptools ];

  # onlykey-agent requires a patched version of libagent
  lib-agent = python3Packages.libagent.overridePythonAttrs (old: rec {
    pname = "lib-agent";
    version = "1.0.9";
    src = fetchPypi {
      pname = "lib_agent";
      inherit version;
      hash = "sha256-4CN6G+QiP60InrzUVM3tll7sGEkQNL8DoAW4XSXdJ/8=";
    };

    dependencies = old.dependencies ++ (with python3Packages; [ pycryptodome ]);

    # the sdist has no tests
    doCheck = false;
    pythonImportsCheck = [ "libagent" ];

    meta = old.meta // {
      description = "Using OnlyKey as hardware SSH and GPG agent";
      homepage = "https://github.com/trustcrypto/onlykey-agent/tree/ledger";
      maintainers = with lib.maintainers; [ kalbasit ];
    };
  });

  dependencies = [
    finalAttrs.lib-agent
    python3Packages.onlykey
  ];

  # upstream installs onlykey_agent.py via `scripts=`, but the console scripts import it as a module
  postInstall = ''
    mkdir $out/${python3Packages.python.sitePackages}/onlykey_agent
    mv $out/bin/onlykey_agent.py $out/${python3Packages.python.sitePackages}/onlykey_agent/__init__.py
    chmod a-x $out/${python3Packages.python.sitePackages}/onlykey_agent/__init__.py
  '';

  pythonImportsCheck = [ "onlykey_agent" ];

  passthru.updateScript = _experimental-update-script-combinators.sequence [
    (nix-update-script { })
    (nix-update-script { attrPath = "onlykey-agent.lib-agent"; })
  ];

  meta = {
    license = lib.licenses.lgpl3Only;
    maintainers = with lib.maintainers; [ kalbasit ];
    description = "Using OnlyKey as hardware SSH/GPG agent";
    homepage = "https://github.com/trustcrypto/onlykey-agent";
    mainProgram = "onlykey-agent";
  };
})
