var groups = [
  { id: "panes", items: [
    { key: "h", id: "splitBelow" },
    { key: "v", id: "splitBeside" },
    { key: "Arrows", id: "movePane" },
    { key: "z", id: "zoom" },
    { key: "[", id: "scroll" },
    { key: "x", id: "closePane" }
  ] },
  { id: "windows", items: [
    { key: "c", id: "newWindow" },
    { key: "r", id: "renameWindow" },
    { key: "1-9", id: "goToWindow" },
    { key: "w", id: "chooseWindow" },
    { key: "k", id: "closeWindow", confirm: true }
  ] },
  { id: "sessions", items: [
    { key: "C", id: "newSession" },
    { key: "R", id: "renameSession" },
    { key: "N", id: "nextSession" },
    { key: "s", id: "chooseSession" },
    { key: "d", id: "detach" },
    { key: "K", id: "closeSession", confirm: true }
  ] }
]

var help = { key: "?", id: "allKeys" }

var labels = { "Arrows": "← ↑ ↓ →", "1-9": "1 – 9" }

var arrows = ["Left", "Right", "Up", "Down"]

function label(key) {
  return labels[key] || key
}

function pressable(item) {
  return !labels[item.key]
}

function itemFor(key) {
  if (key === help.key) return help
  var wanted = arrows.indexOf(key) >= 0 ? "Arrows" : /^[1-9]$/.test(key) ? "1-9" : key
  for (var g = 0; g < groups.length; g++)
    for (var i = 0; i < groups[g].items.length; i++)
      if (groups[g].items[i].key === wanted) return groups[g].items[i]
  return null
}

function latestClient(raw) {
  var latest = null
  String(raw || "").split("\n").forEach(function(line) {
    var match = line.match(/^(\d+) (\S+) (\S+) (.+)$/)
    if (!match) return
    var activity = Number(match[1])
    if (latest && latest.activity >= activity) return
    latest = { activity: activity, prefix: match[2], name: match[3], session: match[4] }
  })
  return latest
}

function prefixLabel(prefix) {
  return prefix.replace(/C-/g, "Ctrl+").replace(/M-/g, "Alt+").replace(/S-/g, "Shift+")
}
