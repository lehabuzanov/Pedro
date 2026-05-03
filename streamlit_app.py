import base64
import json
from pathlib import Path

import streamlit as st
import streamlit.components.v1 as components


ROOT = Path(__file__).parent


def image_data_url(relative_path: str) -> str:
    path = ROOT / relative_path
    data = base64.b64encode(path.read_bytes()).decode("ascii")
    return f"data:image/png;base64,{data}"


ASSETS = {
    "backgrounds": {
        "room1": image_data_url("Фон/1.png"),
        "room2": image_data_url("Фон/2.png"),
        "room2Open": image_data_url("Фон/2.1.png"),
        "room3": image_data_url("Фон/3.png"),
        "room4": image_data_url("Фон/4.png"),
    },
    "portal": [
        image_data_url("Портал/портал 1.png"),
        image_data_url("Портал/портал 2.png"),
        image_data_url("Портал/портал 3.png"),
        image_data_url("Портал/портал 4.png"),
    ],
    "cat": {
        "down": {
            "idle": image_data_url("вниз/На месте вниз.png"),
            "walk": [
                image_data_url("вниз/На месте вниз.png"),
                image_data_url("вниз/идет вниз 1.png"),
                image_data_url("вниз/идет вниз 2.png"),
                image_data_url("вниз/идет вниз3.png"),
            ],
            "jump": [
                image_data_url("вниз/На месте вниз.png"),
                image_data_url("вниз/прыжок вниз 1.png"),
                image_data_url("вниз/прыжок вниз 2.png"),
                image_data_url("вниз/прыжок вниз 3.png"),
            ],
        },
        "up": {
            "idle": image_data_url("вверх/на месте вверх.png"),
            "walk": [
                image_data_url("вверх/на месте вверх.png"),
                image_data_url("вверх/идет вверх 1.png"),
                image_data_url("вверх/идет вверх 2.png"),
                image_data_url("вверх/идет вверх 3.png"),
            ],
            "jump": [
                image_data_url("вверх/на месте вверх.png"),
                image_data_url("вверх/прыжок вверх 1.png"),
                image_data_url("вверх/прыжок вверх 2.png"),
                image_data_url("вверх/прыжок вверх 3.png"),
            ],
        },
        "left": {
            "idle": image_data_url("влево/На месте влево.png"),
            "walk": [
                image_data_url("влево/На месте влево.png"),
                image_data_url("влево/идет влево 1.png"),
                image_data_url("влево/идет влево 2.png"),
                image_data_url("влево/идет влево 3.png"),
            ],
            "jump": [
                image_data_url("влево/На месте влево.png"),
                image_data_url("влево/прыжок влево 1.png"),
                image_data_url("влево/прыжок влево 2.png"),
                image_data_url("влево/прыжок влево 3.png"),
            ],
        },
        "right": {
            "idle": image_data_url("вправо/на месте вправо.png"),
            "walk": [
                image_data_url("вправо/на месте вправо.png"),
                image_data_url("вправо/идет вправо 1.png"),
                image_data_url("вправо/идет вправо 2.png"),
                image_data_url("вправо/идет вправо 3.png"),
            ],
            "jump": [
                image_data_url("вправо/на месте вправо.png"),
                image_data_url("вправо/прыжок враво 1.png"),
                image_data_url("вправо/прыжок вправо 2.png"),
                image_data_url("вправо/прыжок вправо 3.png"),
            ],
        },
    },
}


GAME_HTML = r"""
<!doctype html>
<html>
<head>
  <meta charset="utf-8" />
  <style>
    html, body {
      margin: 0;
      padding: 0;
      width: 100%;
      background: #fff7ef;
      overflow: hidden;
      font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
    }

    #wrap {
      width: min(100vw, 1672px);
      margin: 0 auto;
      position: relative;
      aspect-ratio: 1672 / 941;
      background: #fff7ef;
      outline: none;
    }

    canvas {
      width: 100%;
      height: 100%;
      display: block;
      cursor: default;
      user-select: none;
      -webkit-user-select: none;
    }

    #loading {
      position: absolute;
      inset: 0;
      display: grid;
      place-items: center;
      color: #76553c;
      font-size: 18px;
      background: #fff7ef;
    }
  </style>
</head>
<body>
  <div id="wrap" tabindex="0">
    <canvas id="game" width="1672" height="941"></canvas>
    <div id="loading">Загрузка...</div>
  </div>

  <script>
    const ASSETS = __ASSETS__;

    const VIEW_W = 1672;
    const VIEW_H = 941;
    const ROOM_ONE = 0;
    const ROOM_TWO = 1;
    const ROOM_TWO_OPEN = 2;
    const ROOM_THREE = 3;
    const ROOM_FOUR = 4;

    const WALK_SPEED = 285;
    const PLAYBACK_SPEED = 8;
    const JUMP_PLAYBACK_SPEED = 9;
    const JUMP_DURATION = 0.58;
    const JUMP_DISTANCE = 185;
    const JUMP_HEIGHT = 135;
    const JUMP_DIRECTION_GRACE = 0.18;
    const MIN_WALK_Y = 250;
    const MAX_WALK_Y = 865;
    const FAR_SCALE = 0.34;
    const NEAR_SCALE = 0.62;
    const RIGHT_EDGE_X = VIEW_W - 85;
    const PORTAL_DURATION = 5;
    const MAX_PORTAL_BLUR = 18;

    const DOOR_RECT = {x: 1450, y: 435, w: 185, h: 230};
    const DOOR_APPROACH = {x: 1535, y: 615};
    const DOOR_DISTANCE = 260;
    const ROOM2_CLOSED_RECT = {x: 210, y: 55, w: 285, h: 420};
    const ROOM2_PASSAGE_RECT = {x: 220, y: 75, w: 220, h: 405};
    const ROOM2_APPROACH = {x: 360, y: 560};
    const ROOM2_DISTANCE = 175;

    const canvas = document.getElementById("game");
    const wrap = document.getElementById("wrap");
    const loading = document.getElementById("loading");
    const ctx = canvas.getContext("2d");
    const sceneCanvas = document.createElement("canvas");
    sceneCanvas.width = VIEW_W;
    sceneCanvas.height = VIEW_H;
    const scene = sceneCanvas.getContext("2d");

    const keys = {
      left: false,
      right: false,
      up: false,
      down: false,
      jump: false,
      ctrl: false,
    };

    const game = {
      room: ROOM_ONE,
      cat: {
        x: 836,
        y: 610,
        scale: 0.5,
        facing: "down",
        anim: "idle",
        animTime: 0,
        visualOffsetY: 0,
      },
      portal: {
        active: false,
        elapsed: 0,
        targetRoom: ROOM_TWO,
        roomFourSpawnY: 700,
      },
      jump: {
        active: false,
        elapsed: 0,
        startX: 0,
        startY: 0,
        targetX: 0,
        targetY: 0,
        dirX: 0,
        dirY: 0,
      },
      wasJumpPressed: false,
      lastTime: 0,
    };

    let images;

    function loadImage(src) {
      return new Promise((resolve, reject) => {
        const img = new Image();
        img.onload = () => resolve(img);
        img.onerror = reject;
        img.src = src;
      });
    }

    async function loadTree(value) {
      if (typeof value === "string") {
        return loadImage(value);
      }
      if (Array.isArray(value)) {
        return Promise.all(value.map(loadTree));
      }
      const out = {};
      await Promise.all(Object.entries(value).map(async ([key, child]) => {
        out[key] = await loadTree(child);
      }));
      return out;
    }

    function rectContains(rect, point) {
      return point.x >= rect.x && point.x <= rect.x + rect.w && point.y >= rect.y && point.y <= rect.y + rect.h;
    }

    function distance(a, b) {
      return Math.hypot(a.x - b.x, a.y - b.y);
    }

    function canEnterHouse() {
      return !game.portal.active && game.room === ROOM_ONE && distance(game.cat, DOOR_APPROACH) <= DOOR_DISTANCE;
    }

    function canOpenRoomTwoDoor() {
      return !game.portal.active && game.room === ROOM_TWO && distance(game.cat, ROOM2_APPROACH) <= ROOM2_DISTANCE;
    }

    function canEnterRoomThree() {
      return !game.portal.active && game.room === ROOM_TWO_OPEN && distance(game.cat, ROOM2_APPROACH) <= ROOM2_DISTANCE;
    }

    function getInputVector() {
      let x = 0;
      let y = 0;
      if (keys.left) x -= 1;
      if (keys.right) x += 1;
      if (keys.up) y -= 1;
      if (keys.down) y += 1;
      const len = Math.hypot(x, y);
      if (len > 0) return {x: x / len, y: y / len, rawX: x, rawY: y};
      return {x: 0, y: 0, rawX: 0, rawY: 0};
    }

    function facingFromVector(vector) {
      if (vector.rawX > 0 || vector.x > 0) return "right";
      if (vector.rawX < 0 || vector.x < 0) return "left";
      if (vector.rawY < 0 || vector.y < 0) return "up";
      return "down";
    }

    function clampCat() {
      game.cat.x = Math.max(85, Math.min(RIGHT_EDGE_X, game.cat.x));
      game.cat.y = Math.max(MIN_WALK_Y, Math.min(MAX_WALK_Y, game.cat.y));
    }

    function clampedPosition(x, y) {
      return {
        x: Math.max(85, Math.min(RIGHT_EDGE_X, x)),
        y: Math.max(MIN_WALK_Y, Math.min(MAX_WALK_Y, y)),
      };
    }

    function updateScale(dt) {
      const depth = Math.max(0, Math.min(1, (game.cat.y - MIN_WALK_Y) / (MAX_WALK_Y - MIN_WALK_Y)));
      const target = FAR_SCALE + (NEAR_SCALE - FAR_SCALE) * depth;
      const factor = Math.min(dt * 12, 1);
      game.cat.scale += (target - game.cat.scale) * factor;
    }

    function startPortal(targetRoom) {
      if (game.portal.active) return;
      game.portal.active = true;
      game.portal.elapsed = 0;
      game.portal.targetRoom = targetRoom;
      game.jump.active = false;
      game.cat.visualOffsetY = 0;
      game.cat.anim = "idle";
    }

    function finishPortal() {
      const target = game.portal.targetRoom;
      game.portal.active = false;
      game.portal.elapsed = 0;

      if (target === ROOM_TWO) {
        game.room = ROOM_TWO;
        game.cat.x = 365;
        game.cat.y = 625;
        game.cat.facing = "down";
      } else if (target === ROOM_THREE) {
        game.room = ROOM_THREE;
        game.cat.x = 835;
        game.cat.y = 700;
        game.cat.facing = "down";
      } else if (target === ROOM_FOUR) {
        game.room = ROOM_FOUR;
        game.cat.x = 130;
        game.cat.y = Math.max(MIN_WALK_Y, Math.min(MAX_WALK_Y, game.portal.roomFourSpawnY));
        game.cat.facing = "right";
      }

      game.cat.anim = "idle";
      game.cat.visualOffsetY = 0;
      updateScale(1);
    }

    function openRoomTwoDoor() {
      game.room = ROOM_TWO_OPEN;
    }

    function startJump(vector) {
      game.jump.active = true;
      game.jump.elapsed = 0;
      game.jump.startX = game.cat.x;
      game.jump.startY = game.cat.y;
      game.jump.targetX = game.cat.x;
      game.jump.targetY = game.cat.y;
      setJumpDirection(vector);
      game.cat.anim = "jump";
      game.cat.animTime = 0;
    }

    function setJumpDirection(vector) {
      game.jump.dirX = vector.x;
      game.jump.dirY = vector.y;
      if (Math.hypot(vector.x, vector.y) > 0) {
        game.cat.facing = facingFromVector(vector);
        const target = clampedPosition(
          game.jump.startX + vector.x * JUMP_DISTANCE,
          game.jump.startY + vector.y * JUMP_DISTANCE
        );
        game.jump.targetX = target.x;
        game.jump.targetY = target.y;
      } else {
        game.jump.targetX = game.jump.startX;
        game.jump.targetY = game.jump.startY;
      }
    }

    function tryUpdateJumpDirection(vector) {
      if (Math.hypot(game.jump.dirX, game.jump.dirY) > 0) return;
      if (game.jump.elapsed > JUMP_DIRECTION_GRACE) return;
      setJumpDirection(vector);
    }

    function updateJump(dt) {
      game.jump.elapsed += dt;
      const progress = Math.max(0, Math.min(1, game.jump.elapsed / JUMP_DURATION));
      const smooth = progress * progress * (3 - 2 * progress);
      const arc = Math.sin(progress * Math.PI) * JUMP_HEIGHT;

      game.cat.x = game.jump.startX + (game.jump.targetX - game.jump.startX) * smooth;
      game.cat.y = game.jump.startY + (game.jump.targetY - game.jump.startY) * smooth;
      game.cat.visualOffsetY = -arc;

      if (progress >= 1) {
        game.jump.active = false;
        game.cat.x = game.jump.targetX;
        game.cat.y = game.jump.targetY;
        game.cat.visualOffsetY = 0;
        game.cat.anim = "idle";
      }
    }

    function tryStartRoomFourEdgeTransition(vector) {
      if (game.portal.active || game.room !== ROOM_THREE || vector.x <= 0) return;
      if (game.cat.x < RIGHT_EDGE_X - 0.5) return;
      game.portal.roomFourSpawnY = game.cat.y;
      startPortal(ROOM_FOUR);
    }

    function update(dt) {
      game.cat.animTime += dt;
      const vector = getInputVector();

      if (game.portal.active) {
        game.portal.elapsed += dt;
        if (game.portal.elapsed >= PORTAL_DURATION) {
          finishPortal();
        }
        updateScale(dt);
        return;
      }

      if (game.jump.active) {
        tryUpdateJumpDirection(vector);
        game.wasJumpPressed = keys.jump;
        updateJump(dt);
        updateScale(dt);
        return;
      }

      if (keys.jump && !game.wasJumpPressed) {
        game.wasJumpPressed = true;
        startJump(vector);
        updateScale(dt);
        return;
      }

      game.wasJumpPressed = keys.jump;

      if (Math.hypot(vector.x, vector.y) > 0) {
        game.cat.facing = facingFromVector(vector);
        game.cat.anim = "walk";
        if (!keys.ctrl) {
          game.cat.x += vector.x * WALK_SPEED * dt;
          game.cat.y += vector.y * WALK_SPEED * dt;
          clampCat();
          tryStartRoomFourEdgeTransition(vector);
        }
      } else {
        game.cat.anim = "idle";
      }

      updateScale(dt);
    }

    function currentBackground() {
      if (game.room === ROOM_TWO) return images.backgrounds.room2;
      if (game.room === ROOM_TWO_OPEN) return images.backgrounds.room2Open;
      if (game.room === ROOM_THREE) return images.backgrounds.room3;
      if (game.room === ROOM_FOUR) return images.backgrounds.room4;
      return images.backgrounds.room1;
    }

    function drawArch(context, leftBottom, rightBottom, sideTopY, archTopY, closeShape) {
      const centerX = (leftBottom.x + rightBottom.x) * 0.5;
      const radiusX = Math.abs(rightBottom.x - leftBottom.x) * 0.5;
      const radiusY = sideTopY - archTopY;
      context.beginPath();
      context.moveTo(leftBottom.x, leftBottom.y);
      context.lineTo(leftBottom.x, sideTopY);
      for (let i = 0; i <= 18; i++) {
        const t = Math.PI - Math.PI * i / 18;
        context.lineTo(centerX + Math.cos(t) * radiusX, sideTopY - Math.sin(t) * radiusY);
      }
      context.lineTo(rightBottom.x, sideTopY);
      context.lineTo(rightBottom.x, rightBottom.y);
      if (closeShape) context.closePath();
    }

    function strokeInteractiveOutline(context, type) {
      context.save();
      context.lineJoin = "round";
      context.lineCap = "round";
      context.shadowColor = "rgba(255,255,255,0.7)";
      context.shadowBlur = 14;
      context.strokeStyle = "rgba(255,255,255,0.36)";
      context.lineWidth = 12;

      if (type === "closed") {
        drawArch(context, {x: 221, y: 461}, {x: 481, y: 461}, 181, 35, true);
      } else {
        drawArch(context, {x: 226, y: 458}, {x: 428, y: 458}, 186, 82, false);
      }
      context.stroke();

      context.shadowBlur = 0;
      context.strokeStyle = "rgba(255,255,255,0.86)";
      context.lineWidth = 3;
      if (type === "closed") {
        drawArch(context, {x: 221, y: 461}, {x: 481, y: 461}, 181, 35, true);
      } else {
        drawArch(context, {x: 226, y: 458}, {x: 428, y: 458}, 186, 82, false);
      }
      context.stroke();
      context.restore();
    }

    function drawDoorHint(context) {
      context.save();
      context.font = "700 42px system-ui, sans-serif";
      context.textAlign = "center";
      context.textBaseline = "middle";
      context.lineWidth = 8;
      context.strokeStyle = "rgba(255,232,184,0.96)";
      context.fillStyle = "rgb(140,79,33)";
      context.shadowColor = "rgba(82,46,20,0.35)";
      context.shadowBlur = 4;
      context.strokeText("Войти", 1537, 419);
      context.fillText("Войти", 1537, 419);
      context.restore();
    }

    function catFrame() {
      const set = images.cat[game.cat.facing];
      if (game.cat.anim === "idle") return set.idle;
      if (game.cat.anim === "jump") {
        const index = Math.min(set.jump.length - 1, Math.floor(game.jump.elapsed * JUMP_PLAYBACK_SPEED));
        return set.jump[index];
      }
      const frames = set.walk;
      const index = Math.floor(game.cat.animTime * PLAYBACK_SPEED) % frames.length;
      return frames[index];
    }

    function drawCat(context) {
      const img = catFrame();
      const w = img.width * game.cat.scale;
      const h = img.height * game.cat.scale;
      context.drawImage(img, game.cat.x - w / 2, game.cat.y - h / 2 + game.cat.visualOffsetY, w, h);
    }

    function drawPortal(context) {
      const index = Math.floor(game.portal.elapsed * 18) % images.portal.length;
      const img = images.portal[index];
      const scale = 0.92;
      const w = img.width * scale;
      const h = img.height * scale;
      context.drawImage(img, VIEW_W / 2 - w / 2, VIEW_H / 2 - h / 2, w, h);
    }

    function drawScene(context) {
      context.clearRect(0, 0, VIEW_W, VIEW_H);
      context.drawImage(currentBackground(), 0, 0, VIEW_W, VIEW_H);

      if (canEnterHouse()) drawDoorHint(context);
      if (canOpenRoomTwoDoor()) strokeInteractiveOutline(context, "closed");
      if (canEnterRoomThree()) strokeInteractiveOutline(context, "open");

      drawCat(context);
    }

    function draw() {
      drawScene(scene);
      ctx.clearRect(0, 0, VIEW_W, VIEW_H);

      if (game.portal.active) {
        const progress = Math.max(0, Math.min(1, game.portal.elapsed / PORTAL_DURATION));
        const blur = progress * progress * MAX_PORTAL_BLUR;
        ctx.save();
        ctx.filter = `blur(${blur}px)`;
        ctx.drawImage(sceneCanvas, 0, 0);
        ctx.restore();
        drawPortal(ctx);
      } else {
        ctx.drawImage(sceneCanvas, 0, 0);
      }
    }

    function loop(timestamp) {
      if (!game.lastTime) game.lastTime = timestamp;
      const dt = Math.min((timestamp - game.lastTime) / 1000, 0.05);
      game.lastTime = timestamp;
      update(dt);
      draw();
      requestAnimationFrame(loop);
    }

    function canvasPoint(event) {
      const rect = canvas.getBoundingClientRect();
      return {
        x: (event.clientX - rect.left) * VIEW_W / rect.width,
        y: (event.clientY - rect.top) * VIEW_H / rect.height,
      };
    }

    function updateCursor(event) {
      const point = canvasPoint(event);
      const interactive =
        (canEnterHouse() && rectContains(DOOR_RECT, point)) ||
        (canOpenRoomTwoDoor() && rectContains(ROOM2_CLOSED_RECT, point)) ||
        (canEnterRoomThree() && rectContains(ROOM2_PASSAGE_RECT, point));
      canvas.style.cursor = interactive ? "pointer" : "default";
    }

    canvas.addEventListener("mousemove", updateCursor);
    canvas.addEventListener("mousedown", (event) => {
      wrap.focus();
      const point = canvasPoint(event);
      if (canEnterHouse() && rectContains(DOOR_RECT, point)) {
        startPortal(ROOM_TWO);
      } else if (canOpenRoomTwoDoor() && rectContains(ROOM2_CLOSED_RECT, point)) {
        openRoomTwoDoor();
      } else if (canEnterRoomThree() && rectContains(ROOM2_PASSAGE_RECT, point)) {
        startPortal(ROOM_THREE);
      }
      updateCursor(event);
    });

    function setKey(event, pressed) {
      const key = event.key.toLowerCase();
      let handled = true;
      if (key === "arrowleft" || key === "a") keys.left = pressed;
      else if (key === "arrowright" || key === "d") keys.right = pressed;
      else if (key === "arrowup" || key === "w") keys.up = pressed;
      else if (key === "arrowdown" || key === "s") keys.down = pressed;
      else if (key === " ") keys.jump = pressed;
      else if (key === "control") keys.ctrl = pressed;
      else handled = false;
      if (handled) event.preventDefault();
    }

    window.addEventListener("keydown", (event) => setKey(event, true));
    window.addEventListener("keyup", (event) => setKey(event, false));
    window.addEventListener("blur", () => {
      keys.left = keys.right = keys.up = keys.down = keys.jump = keys.ctrl = false;
    });

    loadTree(ASSETS).then((loaded) => {
      images = loaded;
      loading.style.display = "none";
      wrap.focus();
      requestAnimationFrame(loop);
    }).catch((error) => {
      loading.textContent = "Не удалось загрузить ассеты: " + error;
      console.error(error);
    });
  </script>
</body>
</html>
"""


st.set_page_config(page_title="Pedra Cat Walk", layout="wide")
st.markdown(
    """
    <style>
    .block-container {
        padding-top: 1rem;
        padding-bottom: 1rem;
        max-width: 1720px;
    }
    h1 {
        display: none;
    }
    </style>
    """,
    unsafe_allow_html=True,
)

html = GAME_HTML.replace("__ASSETS__", json.dumps(ASSETS, ensure_ascii=False))
components.html(html, height=820, scrolling=False)
