{ pkgs, ... }:

let
  # Библиотеки Nix
  nixLibs = with pkgs; [
    # Базовые библиотеки компилятора
    stdenv.cc.cc.lib
    zlib
    libGL
    glib

    # Библиотеки X11 и Wayland для графического интерфейса
    libxkbcommon
    wayland
    libXext
    libX11
    libXrender
    libXtst
    libXi
    libXcursor
    libXrandr

    # Шрифты и рендеринг текста
    freetype
    fontconfig

    # Компиляторы
    gcc
    gnumake
    pkg-config
  ];
in {
  # Разрешение запускать готовые скомпилированные программы из других дистрибутивов
  programs.nix-ld.enable = true;

  # Слияние всех библиотек в одно окружение
  programs.nix-ld.libraries = nixLibs;

  # Решение проблемы ошибки ImportError: libstdc++.so.6 для python пакетов
  environment.sessionVariables.LD_LIBRARY_PATH = [
    "${pkgs.stdenv.cc.cc.lib}/lib"
  ];
}
