<h1 align="center">Tutorial Implementasi SoC di Board DE10-Standard</h1>

<p align="center">
  Panduan langkah demi langkah merancang System-on-Chip (SoC) berbasis prosesor <b>RISC-V Nios V</b> pada board FPGA <b>Cyclone V DE10-Standard</b>, mulai dari pembuatan Custom IP Verilog, simulasi ModelSim, hingga uji coba langsung di hardware.
</p>

<p align="center">
  <a href="https://www.youtube.com/watch?v=R4IGjFx6B5I">
    <img src="https://img.youtube.com/vi/R4IGjFx6B5I/maxresdefault.jpg" alt="Tutorial implementasi SoC di board DE10-standard" width="75%">
  </a>
</p>

<p align="center">
  <a href="https://www.youtube.com/watch?v=R4IGjFx6B5I">
    <img src="https://img.shields.io/badge/Tonton_di_YouTube-FF0000?style=for-the-badge&logo=youtube&logoColor=white" alt="Tonton di YouTube">
  </a>
</p>

---

### Arsitektur SoC
* **Prosesor:** Intel/Altera RISC-V Nios V/m Microcontroller IP
* **Memori:** On-Chip Memory (RAM/ROM) 131.072 byte
* **Komunikasi:** JTAG UART
* **Custom IP:** Modul Verilog (`custom_ip.v`) dengan register 10-bit via bus Avalon untuk kontrol 10 LED
* **Software:** Program C (`hello.c`) dengan pola LED bergantian `0x155` dan `0x2AA` tiap 0,5 detik

### Tahapan di Video
1. Setup proyek di Quartus Prime Lite 25.1 & pembuatan `custom_ip.v`
2. Perakitan SoC dan integrasi Custom IP di Platform Designer
3. Pembuatan & build program C (`hello.c`) di Ashling RiscFree IDE
4. Inisialisasi RAM (`.hex`) & simulasi waveform di ModelSim
5. Konfigurasi Pin Planner, kompilasi, dan demo langsung di board DE10-Standard

---
