{ swapSize }:

{
  swapDevices = [
    {
      device = "/swapfile";
      size = swapSize;
    }
  ];
}
