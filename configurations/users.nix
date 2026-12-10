{ pkgs, inputs, ... }:
let
  rPackagesList = with pkgs.rPackages; [
    ggbeeswarm
    jsonlite
    languageserver
    RPostgres
    tidyverse
    unglue
  ];
  rWithPackages = pkgs.rWrapper.override { packages = rPackagesList; };
  arkWithPackages = pkgs.ark.override { R = rWithPackages; };
  system = pkgs.stdenv.hostPlatform.system;
  llmAgents = inputs.llm-agents.packages.${system};
  # msga picks fallback fonts by its own ranking, not fontconfig; put IBM Plex Sans Thai Looped ahead of Noto Sans Thai
  msga = inputs.msga.packages.${system}.default.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/text/fonts.cpp --replace-fail \
        '        return 40;' \
        '        return 40;
          if (!std::strcmp(n, "ibm plex sans thai looped"))
              return 5;'
    '';
  });
  nonoWrap = import ../helpers/nono-wrap.nix {
    inherit pkgs;
    inherit (llmAgents) nono;
  };
  claudeAgentAcp = nonoWrap {
    pkg = llmAgents.claude-agent-acp;
    name = "claude-agent-acp";
    profile = "claude-dev";
    nonoArgs = [ "--allow-cwd" ];
  };
  claudeCode = nonoWrap {
    pkg = llmAgents.claude-code;
    name = "claude";
    profile = "claude-dev";
    nonoArgs = [ "--allow-cwd" ];
  };
  piAgent = nonoWrap {
    pkg = llmAgents.pi.overrideAttrs (
      finalAttrs: previousAttrs: {
        # Save npm extension in pi agent folder instead of global
        postFixup = ''
          wrapProgram $out/bin/pi \
            --set NPM_CONFIG_PREFIX "/home/lkz/.pi/agent/.npm/" \
            --set NPM_CONFIG_CACHE "/home/lkz/.pi/agent/.npm-cache/"
        '';
      }
    );
    name = "pi";
    profile = "pi-dev";
    nonoArgs = [ "--allow-cwd" ];
    tmpDir = "/tmp/pi-$(id -u)";
  };
  helium = inputs.helium.packages.${system}.default.override {
    # Upstream passes this flag through a shell-expansion idiom, but
    # wrapGAppsHook3 builds a makeBinaryWrapper that never expands it, so the
    # browser silently falls back to XWayland and never sees the output scale.
    flags = [ "--ozone-platform-hint=auto" ];
  };
in
{
  environment.sessionVariables.JUPYTER_PATH = pkgs.jupyter-kernel.create {
    definitions = {
      ark = (pkgs.r-ark-kernel.override { ark = arkWithPackages; }).definition;
      deno = {
        displayName = "deno";
        argv = [
          "${pkgs.deno}/bin/deno"
          "jupyter"
          "--kernel"
          "--conn"
          "{connection_file}"
        ];
        language = "typescript";
        logo32 = null;
        logo64 = null;
      };
    };
  };

  # Access tokens last ~8h and only a claude CLI run renews the file that
  # usage widgets (dux) read
  systemd.user = {
    services.claude-token-refresh = {
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${llmAgents.claude-code}/bin/claude auth status";
        StandardOutput = "null";
        Restart = "on-failure";
        RestartSec = "1min";
      };
    };
    timers.claude-token-refresh = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnStartupSec = "1min";
        OnCalendar = "hourly";
        Persistent = true;
      };
    };
  };

  users = {
    users.lkz = {
      isNormalUser = true;
      description = "Withee Poositasai";
      extraGroups = [
        "adbusers"
        "docker"
        "input"
        "kvm"
        "networkmanager"
        "render"
        "wheel"
        "video"
      ];
      packages =
        with pkgs;
        [
          act
          android-studio
          android-tools
          arkWithPackages
          authenticator
          bat
          beeper
          blanket
          bruno
          bun
          caddy
          chezmoi
          claudeAgentAcp
          claudeCode
          cloudflared
          codiff
          curtail
          dux-calendar
          decibels
          deno
          dig
          dive
          fastfetch
          fd
          ffmpeg
          ffmpegthumbnailer
          figma-agent
          fzf
          gcc
          gh
          ghostty
          gimp
          gitleaks
          gnome-font-viewer
          gnome-online-accounts-gtk
          gnome-network-displays
          gnome-text-editor
          gnome-themes-extra
          gnumake
          grim
          grc
          gthumb
          helium
          httpie
          hunspell
          hunspellDicts.en_US
          hunspellDicts.th_TH
          inputs.hylki.packages.${system}.default
          image_optim
          imagemagick
          inetutils
          jdk
          jq
          kdePackages.qtdeclarative
          kero
          keybase-gui
          kooha
          krita
          libinput
          libmtp
          libnotify
          libreoffice
          libsecret
          libwebp
          micro
          msga
          nginx-language-server
          nil
          nixd
          nixfmt
          nodejs_24
          nvidia-container-toolkit
          obsidian
          open-pencil-cli
          open-pencil-desktop
          ouch
          packet
          papers
          parallel
          pdfarranger
          piAgent
          pnpm
          psmisc
          (python3.withPackages (
            ps: with ps; [
              ipykernel
              matplotlib
              notebook
              numpy
              pandas
            ]
          ))
          ripgrep
          rWithPackages
          satty
          (scrcpy.overrideAttrs (
            finalAttrs: previousAttrs: {
              # Remove unused console desktop file and fix render black screen issue
              # https://github.com/Genymobile/scrcpy/issues/3229
              postInstall = previousAttrs.postInstall + ''
                rm $out/share/applications/scrcpy-console.desktop
                sed -i 's/\\\\\$SHELL -i -c scrcpy/scrcpy --render-driver=opengles2/g' $out/share/applications/scrcpy.desktop
              '';
            }
          ))
          share-preview
          showtime
          skills
          inputs.spotifast.packages.${system}.default
          strata
          tabularis
          ungoogled-chromium
          uv
          # Patch Vesktop desktop entry for firejail wrap
          (pkgs.makeDesktopItem {
            name = "vesktop";
            desktopName = "Vesktop";
            exec = "vesktop %U";
            icon = "${pkgs.vesktop}/share/icons/hicolor/256x256/apps/vesktop.png";
            startupWMClass = "Vesktop";
            genericName = "Internet Messenger";
            categories = [
              "Network"
              "InstantMessaging"
              "Chat"
            ];
            mimeTypes = [ "x-scheme-handler/discord" ];
          })
          video-trimmer
          wakatime-cli
          wget
          wl-clipboard
          wl-mirror
          xwayland-satellite
          zed-editor
          zoom-us
        ]
        ++ (with llmAgents; [
          agent-browser
          ax
          herdr
          hunk
          nono
          opencode-browse
          rtk
        ]);
    };
  };
}
