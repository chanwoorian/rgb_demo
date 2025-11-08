<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>RGB LED Controller</title>
<style>
  body {
    font-family: 'Segoe UI', sans-serif;
    background: linear-gradient(to bottom, #111, #000);
    color: #eee;
    text-align: center;
    padding: 40px;
  }
  h1 {
    font-size: 2.5em;
    margin-bottom: 20px;
    color: #00ffff;
    text-shadow: 0 0 10px #00ffff;
  }
  .container {
    background: rgba(255,255,255,0.05);
    border-radius: 20px;
    padding: 30px;
    max-width: 450px;
    margin: auto;
    box-shadow: 0 0 30px rgba(0,0,0,0.6);
  }
  .color-preview {
    width: 100%;
    height: 120px;
    border-radius: 15px;
    margin-bottom: 25px;
    border: 2px solid #444;
    transition: background 0.3s;
    box-shadow: 0 0 20px rgba(0,0,0,0.5) inset;
  }
  .slider-container { margin: 15px 0; text-align: left; }
  label { display: block; font-weight: bold; margin-bottom: 4px; font-size: 1.1em; }
  input[type="range"] {
    width: 100%; appearance: none; height: 10px;
    border-radius: 5px; background: #444; outline: none;
  }
  input[type="range"]::-webkit-slider-thumb {
    appearance: none; width: 20px; height: 20px;
    border-radius: 50%; background: #00ffff; cursor: pointer;
    border: 2px solid #fff;
  }
  .value { float: right; color: #aaa; font-size: 0.95em; }
  button {
    margin-top: 20px; padding: 14px 30px; border: none;
    border-radius: 12px; color: white; font-size: 1em;
    cursor: pointer; transition: 0.3s; margin-right: 10px;
  }
  #connect { background: #28a745; }
  #connect:hover { background: #218838; }
  #send { background: #00bfff; }
  #send:hover { background: #0080ff; }
  #toggleRainbow { background: #ff8000; }
  #toggleRainbow:hover { background: #cc6600; }
</style>
</head>
<body>

<h1>RGB LED Controller</h1>
<div class="container">
  <button id="connect">🔌 Connect to Arduino</button>

  <div class="color-preview" id="colorBox"></div>

  <div class="slider-container">
    <label for="r">Red <span id="rVal" class="value">0</span></label>
    <input type="range" id="r" min="0" max="255" value="0">
  </div>
  <div class="slider-container">
    <label for="g">Green <span id="gVal" class="value">0</span></label>
    <input type="range" id="g" min="0" max="255" value="0">
  </div>
  <div class="slider-container">
    <label for="b">Blue <span id="bVal" class="value">0</span></label>
    <input type="range" id="b" min="0" max="255" value="0">
  </div>

  <button id="send">Set Color</button>
  <button id="toggleRainbow">Toggle Rainbow Mode</button>
</div>

<script>
  let port, writer;
  let rainbowMode = true;

  const rSlider = document.getElementById("r");
  const gSlider = document.getElementById("g");
  const bSlider = document.getElementById("b");
  const colorBox = document.getElementById("colorBox");

  function updatePreview() {
    const r = rSlider.value;
    const g = gSlider.value;
    const b = bSlider.value;
    colorBox.style.background = `rgb(${r},${g},${b})`;
    document.getElementById("rVal").innerText = r;
    document.getElementById("gVal").innerText = g;
    document.getElementById("bVal").innerText = b;
  }

  [rSlider, gSlider, bSlider].forEach(slider => slider.addEventListener("input", updatePreview));

  document.getElementById("connect").onclick = async () => {
    try {
      port = await navigator.serial.requestPort();
      await port.open({ baudRate: 9600 });
      writer = port.writable.getWriter();
      alert("✅ Arduino connected successfully!");
    } catch (err) {
      alert("❌ Connection failed: " + err);
    }
  };

  document.getElementById("send").onclick = async () => {
    if (!writer) { alert("Please connect to Arduino first!"); return; }
    const r = rSlider.value;
    const g = gSlider.value;
    const b = bSlider.value;
    const data = `${r},${g},${b}\n`;
    const encoder = new TextEncoder();
    await writer.write(encoder.encode(data));
    rainbowMode = false; 
  };

  document.getElementById("toggleRainbow").onclick = async () => {
    if (!writer) { alert("Please connect to Arduino first!"); return; }
    rainbowMode = !rainbowMode;
    const data = rainbowMode ? "RAINBOW_ON\n" : "RAINBOW_OFF\n";
    const encoder = new TextEncoder();
    await writer.write(encoder.encode(data));
    alert("Rainbow mode " + (rainbowMode ? "ON" : "OFF"));
  };

  updatePreview();
</script>

</body>
</html>
