const data = window.ENZO_ATLAS;
const names = [
  ['Guarda / respiração', 'Caminhada', 'Salto', 'Guarda / agachar / defesa alta / defesa baixa'],
  ['Soco leve', 'Soco forte', 'Chute frontal', 'Chute alto'],
  ['Soco agachado', 'Rasteira', 'Soco no ar', 'Chute no ar']
];
const select = document.getElementById('move');
const canvas = document.getElementById('stage');
const ctx = canvas.getContext('2d');
let paused = false, flipped = false, phase = 0, previous = 0;
names.forEach((rows, sheet) => rows.forEach((name, row) => {
  const option = document.createElement('option');
  option.value = `${sheet},${row}`;
  option.textContent = name;
  select.append(option);
}));
select.onchange = () => { phase = 0; };
document.getElementById('pause').onclick = event => {
  paused = !paused;
  event.target.textContent = paused ? 'Continuar' : 'Pausar';
};
document.getElementById('flip').onclick = () => { flipped = !flipped; };
Promise.all(data.sheets.map(sheet => new Promise((resolve, reject) => {
  const img = new Image();
  img.onload = () => resolve(img);
  img.onerror = () => reject(new Error(`Não foi possível abrir ${sheet.file}`));
  img.src = sheet.file;
}))).then(images => {
  function draw(time) {
    if (!paused) phase += Math.min((time - previous) / 1000, 0.1);
    previous = time;
    const [sheetIndex, row] = select.value.split(',').map(Number);
    const sheet = data.sheets[sheetIndex];
    const sequence = sheetIndex === 0 ? [0, 1, 2, 3] : [0, 0, 1, 1, 2, 3, 3, 3];
    const col = sequence[Math.floor(phase * 8) % sequence.length];
    const frame = sheet.frames[row * 4 + col];
    const [sx, sy, sw, sh] = frame.region;
    const scale = frame.scale;
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    ctx.strokeStyle = '#b493cf'; ctx.setLineDash([6, 6]);
    for (const y of [91, 430]) {
      ctx.beginPath(); ctx.moveTo(30, y); ctx.lineTo(970, y); ctx.stroke();
    }
    ctx.setLineDash([]); ctx.fillStyle = '#cebbdf'; ctx.font = '15px system-ui';
    ctx.fillText('339 px · altura da guarda do Degustador', 30, 75);
    ctx.save(); ctx.translate(500, 430); ctx.scale(flipped ? -1 : 1, 1);
    ctx.drawImage(images[sheetIndex], sx, sy, sw, sh,
      -frame.pivot[0] * scale, -frame.pivot[1] * scale, sw * scale, sh * scale);
    ctx.restore();
    document.getElementById('status').textContent = `${names[sheetIndex][row]} · quadro ${col + 1}/4`;
    requestAnimationFrame(draw);
  }
  requestAnimationFrame(draw);
}).catch(error => { document.getElementById('status').textContent = error.message; });
