{ pkgs, ... }:
{
  # Включение печати через CUPS
  services.printing.enable = true;

  # DCP-9020CDW нативно поддерживает цветную печать по IPP Everywhere/AirPrint.
  # Очередь задаётся декларативно и получает формат, цвет и аппаратные поля
  # непосредственно от принтера без устаревшего PPD-фильтра. DNS-SD URI
  # привязан к имени сервиса, поэтому продолжает работать при смене IP-адреса.
  hardware.printers = {
    ensureDefaultPrinter = "DCP-9020CDW";
    ensurePrinters = [
      {
        name = "DCP-9020CDW";
        description = "Brother DCP-9020CDW";
        deviceUri = "dnssd://Brother%20DCP-9020CDW._ipp._tcp.local/?uuid=e3248000-80ce-11db-8000-30055ca74b7f";
        model = "everywhere";
        ppdOptions = {
          ColorModel = "RGB";
          cupsPrintQuality = "High";
          print-color-mode-default = "color";
          print-quality-default = "5";
        };
      }
    ];
  };

  # IPP Everywhere запрашивает возможности принтера во время создания
  # очереди. Ждём подключения к сети и повторяем попытку, если принтер в этот
  # момент ещё выключен, спит или временно недоступен.
  systemd.services.ensure-printers = {
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    startLimitIntervalSec = 0;
    serviceConfig = {
      Restart = "on-failure";
      RestartSec = "15s";
    };
  };

  # Добавляем поддержку сканера
  hardware.sane = {
    enable = true;
    # Включаем драйвер Brother
    brscan5 = {
      enable = true;
      netDevices = {
        BrotherScanner = {
          model = "DCP-9020CDW";
          ip = "192.168.000.247";
        };
      };
    };

    # Сетевое сканирование
    extraBackends = [ pkgs.sane-airscan ];
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}
