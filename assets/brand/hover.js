// A deterministic instrument study. Keep flight tuning in the Godot simulation.
const $ = selector => document.querySelector(selector)
const hz = 60
const holdTicks = 10 * hz
const halfPad = 1.8
const frames = []
const time = $('#time')
let animation = 0

// A lateral gust overcomes the initial trim. The pilot then corrects the drift.
// The square footprint follows Study.over_pad. Height limits are illustrative.
function record() {
  let x = 0.1, v = 0, count = 0
  for (let tick = 0; tick <= 20 * hz; tick++) {
    const t = tick / hz
    const gust = t >= 2 && t < 3.45
    const wind = gust ? 18 : 8
    const trim = 0.18 * Math.sin(t * 1.65)
    const acceleration = gust ? 3.6 - 1.25 * v : 4.2 * (trim - x) - 3.4 * v
    v += acceleration / hz
    x += v / hz
    const z = 0.16 * Math.sin(1.4 * t)
    const height = 4 + 0.14 * Math.sin(t * 1.2)
    const vertical = 0.168 * Math.cos(t * 1.2)
    const inside = Math.abs(x) <= halfPad && Math.abs(z) <= halfPad
    const valid = inside && Math.abs(height - 4) <= 0.5
    count = valid && tick > 0 && frames[tick - 1].valid ? count + 1 : 0
    frames.push({ x, z, wind, height, vertical, valid, count })
    if (count === holdTicks) break
  }
}
record()
const end = frames.length - 1
const off = frames.findIndex(frame => !frame.valid)
const corrected = frames.findIndex((frame, i) => i > off && frame.valid)
time.max = end
$('#divisions').setAttribute('d', Array.from({ length: 9 }, (_, i) =>
  'M' + ((i + 1) * 25.6) + ' 78v12').join(' '))

function show(tick) {
  const f = frames[tick]
  const done = f.count === holdTicks
  const hold = Math.floor(f.count / 6) / 10
  time.value = tick
  $('#readout').textContent = (tick / hz).toFixed(2) + ' s'
  $('svg').classList.toggle('out', !f.valid)
  $('svg').classList.toggle('done', done)
  $('#goal').textContent = done ? 'Proceed to Pad B' : f.valid ? 'Hold over Pad A' : 'Return to Pad A'
  $('#wind').textContent = String(f.wind).padStart(2, '0') + ' KT'
  $('#timer').textContent = hold.toFixed(1) + ' / 10 s'
  $('#progress').setAttribute('d', 'M0 84h' + (256 * f.count / holdTicks))
  $('#alt').textContent = f.height.toFixed(1) + ' M'
  $('#needle').setAttribute('transform', 'translate(0 ' + (52 - (f.height - 4) * 64) + ')')
  const rate = Math.abs(f.vertical).toFixed(1)
  $('#vertical').textContent = (rate === '0.0' ? '— ' : f.vertical < 0 ? '↓ ' : '↑ ') + rate + ' M/S'
  $('#position').setAttribute('transform', 'translate(' + f.x * 30 + ' ' + f.z * 30 + ')')
  $('#state').textContent = done ? 'HOLD COMPLETE' : f.valid ? 'ON STATION' : 'OFF TARGET'
  $('#offset').textContent = Math.hypot(f.x, f.z).toFixed(1) + ' M'
  const status = done ? 'Ten seconds complete. Pad B is the next target.'
    : !f.valid ? 'Off target. The gust carried the aircraft outside Pad A and reset the hold.'
    : tick >= corrected ? 'Back over Pad A. Keep the dot inside the square for ten uninterrupted seconds.'
    : tick >= 2 * hz ? 'The wind has picked up. Watch the yellow dot drift to the right.'
    : 'On station. The yellow dot shows the aircraft above Pad A.'
  if ($('[role=status]').textContent !== status) $('[role=status]').textContent = status
}

function stop() {
  cancelAnimationFrame(animation)
  animation = 0
  $('#pause').textContent = 'Pause'
  $('#pause').disabled = true
  $('#play').textContent = Number(time.value) === end ? 'Replay' : 'Play from start'
}

function seek(tick) {
  show(tick)
  stop()
  if (tick > 0 && tick < end) {
    $('#pause').disabled = false
    $('#pause').textContent = 'Resume'
  }
}

function play(first) {
  stop()
  const start = performance.now()
  $('#pause').disabled = false
  $('#pause').textContent = 'Pause'
  $('#play').textContent = 'Restart'
  function frame(now) {
    const tick = Math.min(end, first + Math.floor(Math.max(0, now - start) * hz / 1000))
    show(tick)
    if (tick < end) animation = requestAnimationFrame(frame)
    else stop()
  }
  frame(start)
}

$('#play').onclick = () => play(0)
$('#pause').onclick = () => animation ? seek(Number(time.value)) : play(Number(time.value))
$('#steady').onclick = () => seek(hz)
$('#gust').onclick = () => seek(off + 10)
$('#correct').onclick = () => seek(corrected + 2 * hz)
$('#complete').onclick = () => seek(end)
time.oninput = () => seek(Number(time.value))
document.addEventListener('visibilitychange', () => {
  if (document.hidden && animation) seek(Number(time.value))
})
seek(corrected + 384)
