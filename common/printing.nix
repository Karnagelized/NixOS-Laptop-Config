{ pkgs, ... }:
{
  # Включение печати через CUPS
  services.printing.enable = true;

  # DCP-9020CDW нативно поддерживает цветную печать по IPP Everywhere/AirPrint.
  # Очередь задаётся декларативно и получает формат, цвет и аппаратные поля
  # непосредственно от принтера без устаревшего PPD-фильтра.
  hardware.printers = {
    ensureDefaultPrinter = "DCP-9020CDW";
    ensurePrinters = [
      {
        name = "DCP-9020CDW";
        description = "Brother DCP-9020CDW";
        deviceUri = "ipp://192.168.0.247/ipp/print";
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
