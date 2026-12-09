{ ... }:
{
  # Декларативная установка и обновление Flatpak приложений
  services.flatpak = {
    enable = true;

    packages = [
      "org.pgadmin.pgadmin4"
    ];

    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };
  };
}
