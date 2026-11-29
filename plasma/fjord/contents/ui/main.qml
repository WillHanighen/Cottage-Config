pragma ComponentBehavior: Bound

import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root

    Canvas {
        id: landscape
        anchors.fill: parent

        function random(seed: real): real {
            const value = Math.sin(seed * 127.1 + 311.7) * 43758.5453;
            return value - Math.floor(value);
        }

        function ridge(ctx, baseline: real, amplitude: real, seed: int, color: string): void {
            ctx.beginPath();
            ctx.moveTo(0, 900);
            for (let x = 0; x <= 1600; x += 8) {
                const slope = Math.sin(x / 175 + seed) + 0.45 * Math.cos(x / 82 + seed * 2);
                const detail = 0.10 * Math.sin(x / 9 + seed) + 0.05 * Math.cos(x / 4);
                ctx.lineTo(x, baseline + amplitude * (slope + detail));
            }
            ctx.lineTo(1600, 900);
            ctx.closePath();
            ctx.fillStyle = color;
            ctx.fill();
        }

        function tree(ctx, x: real, y: real, height: real, color: string): void {
            ctx.fillStyle = color;
            for (let layer = 0; layer < 4; layer++) {
                const top = y - height + layer * height * 0.19;
                const spread = height * (0.13 + layer * 0.042);
                ctx.beginPath();
                ctx.moveTo(x, top);
                ctx.lineTo(x - spread, top + height * 0.41);
                ctx.lineTo(x + spread, top + height * 0.41);
                ctx.closePath();
                ctx.fill();
            }
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.scale(width / 1600, height / 900);
            const sky = ctx.createLinearGradient(0, 0, 0, 640);
            sky.addColorStop(0, "#101a27");
            sky.addColorStop(0.56, "#32495d");
            sky.addColorStop(1, "#89a6a9");
            ctx.fillStyle = sky;
            ctx.fillRect(0, 0, 1600, 900);

            const moon = ctx.createRadialGradient(1130, 217, 25, 1130, 217, 185);
            moon.addColorStop(0, "rgba(185,211,207,0.21)");
            moon.addColorStop(1, "rgba(185,211,207,0)");
            ctx.fillStyle = moon;
            ctx.fillRect(930, 17, 400, 400);
            ctx.beginPath();
            ctx.arc(1130, 217, 26, 0, 2 * Math.PI);
            ctx.fillStyle = "#c2d5d1";
            ctx.fill();

            for (let star = 0; star < 70; star++) {
                ctx.fillStyle = random(star + 80) > 0.8 ? "#88a9b5" : "#496778";
                ctx.fillRect(random(star + 2) * 1600, random(star + 160) * 200, 1.5, 1.5);
            }

            ridge(ctx, 470, 88, 6, "#506979");
            ridge(ctx, 518, 67, 8, "#3a5266");
            ridge(ctx, 559, 36, 11, "#263f50");

            const water = ctx.createLinearGradient(0, 580, 0, 900);
            water.addColorStop(0, "#476676");
            water.addColorStop(0.55, "#263e51");
            water.addColorStop(1, "#152a3a");
            ctx.fillStyle = water;
            ctx.fillRect(0, 580, 1600, 320);
            for (let ripple = 0; ripple < 190; ripple++) {
                const y = 584 + 316 * random(ripple + 230);
                const x = random(ripple + 490) * 1600;
                ctx.fillStyle = ripple % 4 ? "#38576b" : "#567987";
                ctx.fillRect(x, y, 9 + random(ripple + 111) * 80, y > 720 ? 1.5 : 1);
            }

            for (let side = 0; side < 2; side++) {
                ctx.save();
                if (side) {
                    ctx.translate(1600, 0);
                    ctx.scale(-1, 1);
                }
                ctx.fillStyle = "#172b39";
                ctx.beginPath();
                ctx.moveTo(0, 555);
                ctx.bezierCurveTo(230, 555, 300, 615, 480, 648);
                ctx.bezierCurveTo(335, 663, 150, 709, 0, 745);
                ctx.closePath();
                ctx.fill();
                for (let index = 0; index < 66; index++) {
                    const x = random(index + side * 61 + 730) * 460;
                    const y = 585 + x * 0.139 + random(index + 911) * 12;
                    const size = (18 + random(index + 690) * 59) * (1 - x / 610);
                    tree(ctx, x, y, size, index % 5 ? "#172b39" : "#203847");
                }
                ctx.restore();
            }
        }
    }

    Repeater {
        model: 4
        delegate: Canvas {
            id: fog
            required property int index
            width: root.width * (0.94 + index * 0.14)
            height: root.height * (0.055 + index * 0.016)
            y: root.height * (0.49 + index * 0.052)
            opacity: 0.30 - index * 0.035
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                ctx.scale(width / 256, height / 256);
                const mist = ctx.createRadialGradient(128, 128, 5, 128, 128, 128);
                mist.addColorStop(0, "rgba(163,190,202,0.75)");
                mist.addColorStop(0.46, "rgba(147,179,192,0.40)");
                mist.addColorStop(1, "rgba(147,179,192,0)");
                ctx.fillStyle = mist;
                ctx.fillRect(0, 0, 256, 256);
            }
            SequentialAnimation on x {
                running: root.visible
                loops: Animation.Infinite
                NumberAnimation {
                    from: -root.width * (0.48 - fog.index * 0.05)
                    to: root.width * (0.43 - fog.index * 0.12)
                    duration: 17000 + fog.index * 4000
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    to: -root.width * (0.48 - fog.index * 0.05)
                    duration: 19000 + fog.index * 4000
                    easing.type: Easing.InOutSine
                }
            }
        }
    }

}
