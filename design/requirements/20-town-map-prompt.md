# 마을 맵 다시 그리기 (제미나이 프롬프트)

> 작성 2026-12-28 (Claude, 사용자 요청). 마을 맵을 더 선명한 그림으로 다시 받을 때 쓴다.
> 지금 게임에는 원본(2000x1500)을 키워서 다듬은 그림(5760x4320)이 들어 있다. 윤곽은 또렷하지만
> 꽃 · 간판처럼 작은 것은 원본에 그림 정보가 없어 뭉개져 보인다. 그것까지 살리려면 그림을 새로 받아야 한다.

**원칙은 하나다. 배치는 그대로 두고 선명도만 올린다.** 배치가 같으면 문 · 충돌 · 걷는 길을 고칠 필요가 없다.
조각은 이미 잘라 두었고, 받은 그림을 붙이는 일은 Claude가 한다.

## 순서

1. 제미나이에서 **새 채팅**을 열고 **Pro**로 바꾼다.
2. **5번**부터 한다. `tile_5.jpg`를 첨부하고 아래 5번 프롬프트를 통째로 붙여 넣는다.
   꽃송이 · 지붕 기와 · 창살이 하나하나 보이고 집과 다리가 제자리면 된 것이다. 나머지 여덟 장이 이 그림을 따라가므로,
   마음에 들 때까지 여기서 다시 뽑은 뒤 `5.png`로 받아 둔다.
3. 같은 채팅에서 **2 → 4 → 6 → 8 → 1 → 3 → 7 → 9** 차례로 한다. 매번 두 장을 이 순서로 첨부한다.
   ① 그 번호의 조각 ② 받아 둔 `5.png`
4. 한 장 나올 때마다 조각과 견주어 보고, 틀어졌으면 [다시 부탁하는 문장](#다시-부탁하는-문장)을 붙여 넣는다.
5. **원본 크기로 다운로드**(Download full size)로 **한 장씩** 받는다. 한꺼번에 받거나 화면을 캡처하면 작아진다.
6. `ymy작업` 안에 새 폴더 `맵 조각`을 만들어 `1.png` ~ `9.png`로 넣고 "맵 조각 넣었어"라고 말하면 된다.

조각은 [`town-map-tiles`](town-map-tiles/) 폴더에 있다. 번호는 이렇게 놓인다.

| | 왼쪽 | 가운데 | 오른쪽 |
|---|---|---|---|
| **위** | [1](town-map-tiles/tile_1.jpg) 강 · 주차장 · 가게 | [2](town-map-tiles/tile_2.jpg) 병원 · 공원 | [3](town-map-tiles/tile_3.jpg) 벽돌집 · 숲 |
| **가운데** | [4](town-map-tiles/tile_4.jpg) 돌다리 · 카페 | [5](town-map-tiles/tile_5.jpg) 의사 집 | [6](town-map-tiles/tile_6.jpg) 분수 광장 |
| **아래** | [7](town-map-tiles/tile_7.jpg) 이끼 지붕 집 | [8](town-map-tiles/tile_8.jpg) 다리 · 남쪽 공원 | [9](town-map-tiles/tile_9.jpg) 빨간 지붕 집 · 남색 지붕 집 |

알아 둘 것

- 옆 조각과 일부러 겹치게 잘랐다. 같은 건물이 두 장에 나오는 것이 맞다.
- 도중에 생성 한도에 걸리면 다음에 이어서 하면 된다. 5번 그림을 매번 첨부하므로 새 채팅에서도 같은 프롬프트가 통한다.
- 오류가 뜨면 답변 아래 [다시 실행 → 다시 시도].
- 그림 오른쪽 아래에 제미나이 표시(반투명 별)가 붙어 나와도 그대로 저장한다. 1 ~ 8번의 표시는 옆 조각과 겹치는 자리라 가려진다.
  9번에 남는 것은 붙인 뒤에 어떻게 할지 정한다.
- `.jpg`나 `.webp`로 받아져도 괜찮다. 번호만 맞으면 된다.

## 견주어 볼 것

조각과 받은 그림을 나란히 놓고 세 가지만 본다. 조각마다 꼭 볼 곳은 프롬프트 위에 적어 두었다.

- 문 · 다리 · 횡단보도 · 울타리가 **같은 자리**에 있는가
- 가장자리에서 잘린 것이 **같은 곳에서** 잘렸는가 (화면이 확대되거나 옆으로 밀리지 않았는가)
- 없던 글자 · 사람 · 물건이 생기지 않았는가

조금 어긋난 정도는 붙일 때 맞출 수 있다. 서너 번 다시 뽑아도 안 되면 가장 나은 것을 저장하고 넘어간다.

## 다시 부탁하는 문장

같은 채팅에 그대로 붙여 넣는다. 어디가 틀렸는지 알면 뒤에 한국어로 덧붙여도 된다(예: 다리가 왼쪽으로 옮겨졌어).

**무언가 옮겨졌거나 화면이 확대 · 이동했을 때**

```text
Generate an image. The layout changed. Make the picture again from Image 1, the blurry crop, and compare it with Image 1 from edge to edge: every building, door, fence, path, bridge, crosswalk and tree goes back to exactly the position and size it has in Image 1, and whatever touches an edge in Image 1 touches the same edge in your picture. Nothing moved, added, removed or resized. No zoom. Keep the sharp style. Aspect ratio 4:3.
```

**여전히 흐릴 때**

```text
Generate an image. The picture is still soft. Keep the layout exactly as it is and draw the same picture again, much sharper: crisp dark-brown outlines, clean flat colours, every flower, brick, roof tile, plank and leaf cluster as its own clear shape. No blur, no haze, no noise, no painterly strokes. Aspect ratio 4:3.
```

**글자나 사람이 생겼을 때**

```text
Generate an image. Keep the same picture and the same layout, but remove all letters, words, people and animals. Signs stay blank or keep the simple picture they have in Image 1. Do not change anything else. Aspect ratio 4:3.
```

**색이나 선 굵기가 5번 그림과 다를 때**

```text
Generate an image. Keep the same picture and the same layout, but match Image 2, the finished reference picture: the same outline thickness, the same colours, the same brightness and the same amount of detail. Do not copy the layout of Image 2. Aspect ratio 4:3.
```

## 프롬프트

위에서부터 차례로 쓴다. 상자 하나가 완성된 프롬프트이므로 고치지 말고 통째로 복사한다.

### 첫 번째: 5번 — 의사 집

- **새 채팅** · 첨부: [tile_5.jpg](town-map-tiles/tile_5.jpg) 한 장
- 받으면 볼 것: 의사 집 문과 오른쪽 별채 문, 앞마당 울타리가 트인 곳, 왼쪽 아래 다리, 횡단보도 3개
- 저장: `5.png`

```text
Generate an image. The attached picture is Image 1: a blurry, low-resolution crop of a top-down RPG town map. Redraw exactly this crop as a sharp game background in the highest resolution you can make, aspect ratio 4:3, same framing. This is a clean-up of an existing picture, not a new design.

LAYOUT (most important): keep everything in exactly the same position, size and shape as in Image 1. Every building, door, window, fence, hedge, tree, path, kerb, crosswalk and road line must line up with Image 1 if the two pictures are laid on top of each other. Do not move, add, remove, resize or rotate anything. Do not zoom, crop, shift or extend the picture. Things cut off by the edge stay cut off at the same place. Keep the same number of doors, windows, trees, benches, lamps and crosswalk stripes.

STYLE: the same art style as Image 1, only sharper: clean 2D game-map art for a cozy pixel-art RPG, the same high camera angle, crisp dark-brown outlines of even thickness, flat colours with 3-4 cel-shaded tones per material, light from the upper left, the same colours as Image 1. No blur, no soft focus, no painterly strokes, no noise, no JPEG artifacts, no gradients, no depth of field, no darker edges.

DETAIL: draw each small thing as a clear, readable shape instead of a smudge: single flowers with petals and leaves, bricks, roof tiles, planks, window frames, stepping stones, leaf clusters. Plain surfaces (asphalt, pavement, walls, water) stay clean and flat; the thin square lines of the beige pavement stay evenly spaced. Daylight. No people, no animals, no vehicles. No text and no letters: signs stay blank or keep the same simple picture. No frame around the picture.

WHAT IS IN THIS PICTURE:
- Top left: the lower front of a beige shop (edge of a striped awning, two shop windows with flower boxes, a double glass door) and one potted bush.
- Top right: the lower part of a hedged park garden: four tree trunks with dark shadows on the grass, round bushes with small flowers, an opening in the hedge. In front of the hedge: two small waste bins, a black street lamp, two wooden benches (the right one cut by the edge).
- Upper middle: a horizontal grey asphalt road with a white dashed centre line, white stop lines, two zebra crosswalks and a round manhole cover in the middle of the junction.
- Right: a second road runs from the junction straight down to the bottom edge, with a third zebra crosswalk, a stop line, a dashed centre line and a manhole cover at the bottom edge. Yellow tactile paving at the four pavement corners of the junction.
- Middle left: the right part of a cafe: a flat roof with small vents, small upper windows with flower boxes, a green striped awning, a green side banner with a white coffee cup, shop windows, a brown door, two round tables with chairs, a small wooden stall, a small blackboard.
- Centre: a half-timbered house with a steep dark-brown tiled roof and a chimney, cream walls with brown beams, shuttered windows, flower boxes, a wooden door with stone steps and a small blank sign above it. On its right a lower annex with the same kind of roof, a small round window, a small shuttered window and a second wooden door.
- The garden of this house: a wooden picket fence with an opening at the front, stepping stones leading to both doors, a wooden flower box, a square vegetable patch at the lower right, a tall pot of pink flowers at the left, a small round wooden garden ornament by the right fence, two round bushes behind the house.
- Bottom: two long clipped hedges, a canal with blue water and a rocky bank, a stone footbridge with low walls left of the centre, cut by the bottom edge, and three tree tops touching the bottom edge.
- Right edge: the corners of two hedged flower beds and, at the bottom right, a small conifer and the edge of a red roof.
- Between all of this: light beige square paving with kerbs.
```

### 두 번째: 2번 — 병원 · 공원

- 같은 채팅 · 첨부: ① [tile_2.jpg](town-map-tiles/tile_2.jpg) ② 받아 둔 `5.png`
- 받으면 볼 것: 병원 유리문, 빨간 지붕 집 문과 울타리가 트인 곳, 주차장 아래 난간 사이의 틈, 공원 입구, 횡단보도 2개
- 저장: `2.png`

```text
Generate an image. Two pictures are attached to this message. The first one is Image 1: a blurry, low-resolution crop of a top-down RPG town map. The second one is Image 2: the finished, sharp redraw of a neighbouring crop of the same map. Redraw exactly the crop in Image 1 as a sharp game background in the highest resolution you can make, aspect ratio 4:3, same framing, so that both look drawn by the same artist. This is a clean-up of an existing picture, not a new design.

IMAGE 2 IS ONLY THE STYLE REFERENCE: match its outline thickness, colours, brightness, light and amount of detail. Do not copy its layout, buildings or roads into this picture. Where the same object is visible in both pictures, draw it the same way as in Image 2.

LAYOUT (most important): keep everything in exactly the same position, size and shape as in Image 1. Every building, door, window, fence, hedge, tree, path, kerb, crosswalk and road line must line up with Image 1 if the two pictures are laid on top of each other. Do not move, add, remove, resize or rotate anything. Do not zoom, crop, shift or extend the picture. Things cut off by the edge stay cut off at the same place. Keep the same number of doors, windows, trees, benches, lamps and crosswalk stripes.

STYLE: the same art style as Image 1, only sharper: clean 2D game-map art for a cozy pixel-art RPG, the same high camera angle, crisp dark-brown outlines of even thickness, flat colours with 3-4 cel-shaded tones per material, light from the upper left, the same colours as Image 1. No blur, no soft focus, no painterly strokes, no noise, no JPEG artifacts, no gradients, no depth of field, no darker edges.

DETAIL: draw each small thing as a clear, readable shape instead of a smudge: single flowers with petals and leaves, bricks, roof tiles, planks, window frames, stepping stones, leaf clusters. Plain surfaces (asphalt, pavement, walls, water) stay clean and flat; the thin square lines of the beige pavement stay evenly spaced. Daylight. No people, no animals, no vehicles. No text and no letters: signs stay blank or keep the same simple picture. No frame around the picture.

WHAT IS IN THIS PICTURE:
- Top edge: a row of forest trees.
- Left: a strip of lawn with two wooden benches (the left one cut by the edge); below it a grey asphalt yard with white parking lines.
- Centre left: a light-blue two-storey hospital with grey flat roofs and small roof vents, a big red cross on the front, two rows of three small windows on each side, a blank white sign above a double glass entrance with two pillars, clipped hedges under the windows, a wooden bench on each side of the entrance, a thin yellow line on the ground in front of it, and one tall cypress tree on each side of the building.
- Right end of the yard: white diagonal hatching and three small yellow-and-black posts. Lower edge of the yard: two silver guard rails with a gap between them.
- Right of the hospital: a beige paved path that leads down to the wide beige pavement.
- Right: a cream cottage with a steep red tiled roof and a chimney, shuttered windows, a wooden door with steps under a small tiled porch roof, flower boxes, and a lower wing with an arched wooden door (cut by the right edge). Its garden: a wooden picket fence with an opening at the front, stepping stones, a small tree, flower bushes.
- Lower left: the right half of a beige shop: a flat roof with a small vent, a beige-and-white striped awning, a double glass door, shop windows with flower boxes, one potted bush.
- Lower right: a park garden inside a clipped hedge with an opening at the bottom: round trees with dark shadows on the grass, round bushes with small flowers. In front of the hedge: two small waste bins, a black street lamp, two wooden benches (the right one cut by the edge).
- Bottom: a horizontal grey road with a white dashed centre line, stop lines, two zebra crosswalks and a round manhole cover; two patches of yellow tactile paving on the pavement above it; the tip of a brown roof just touches the bottom edge.
```

### 세 번째: 4번 — 돌다리 · 카페

- 같은 채팅 · 첨부: ① [tile_4.jpg](town-map-tiles/tile_4.jpg) ② 받아 둔 `5.png`
- 받으면 볼 것: 아치 돌다리, 작은 집 문과 울타리가 트인 곳, 카페 문, 오른쪽 아래 다리, 횡단보도 1개
- 저장: `4.png`

```text
Generate an image. Two pictures are attached to this message. The first one is Image 1: a blurry, low-resolution crop of a top-down RPG town map. The second one is Image 2: the finished, sharp redraw of a neighbouring crop of the same map. Redraw exactly the crop in Image 1 as a sharp game background in the highest resolution you can make, aspect ratio 4:3, same framing, so that both look drawn by the same artist. This is a clean-up of an existing picture, not a new design.

IMAGE 2 IS ONLY THE STYLE REFERENCE: match its outline thickness, colours, brightness, light and amount of detail. Do not copy its layout, buildings or roads into this picture. Where the same object is visible in both pictures, draw it the same way as in Image 2.

LAYOUT (most important): keep everything in exactly the same position, size and shape as in Image 1. Every building, door, window, fence, hedge, tree, path, kerb, crosswalk and road line must line up with Image 1 if the two pictures are laid on top of each other. Do not move, add, remove, resize or rotate anything. Do not zoom, crop, shift or extend the picture. Things cut off by the edge stay cut off at the same place. Keep the same number of doors, windows, trees, benches, lamps and crosswalk stripes.

STYLE: the same art style as Image 1, only sharper: clean 2D game-map art for a cozy pixel-art RPG, the same high camera angle, crisp dark-brown outlines of even thickness, flat colours with 3-4 cel-shaded tones per material, light from the upper left, the same colours as Image 1. No blur, no soft focus, no painterly strokes, no noise, no JPEG artifacts, no gradients, no depth of field, no darker edges.

DETAIL: draw each small thing as a clear, readable shape instead of a smudge: single flowers with petals and leaves, bricks, roof tiles, planks, window frames, stepping stones, leaf clusters. Plain surfaces (asphalt, pavement, walls, water) stay clean and flat; the thin square lines of the beige pavement stay evenly spaced. Daylight. No people, no animals, no vehicles. No text and no letters: signs stay blank or keep the same simple picture. No frame around the picture.

WHAT IS IN THIS PICTURE:
- Left: a river with blue water runs from the top edge straight down between grassy banks, passes under a light stone arch bridge that carries the road, and joins a wide canal along the bottom edge. The banks have a narrow edge of earth and stones. At the far left: round trees, bushes and small wild flowers on the grass.
- Top: the end of a sandy path and of a clipped hedge; a vertical grey road with a white dashed centre line, a stop line and a zebra crosswalk; a grey street lamp with a curved arm on the left pavement, a traffic light hanging from a curved arm on the right, a small round blue road sign; yellow tactile paving at both pavement corners.
- Top right: the lower front of a beige shop (edge of a striped awning, two shop windows with flower boxes, a double glass door) with one potted bush on each side.
- Upper middle: a horizontal grey road with a stop line and a white dashed centre line.
- Centre: a small cream cottage with a steep red tiled roof and a chimney, a small round window in the gable, a wooden door with steps under a small tiled canopy, two shuttered windows with flower boxes. Its garden: a wooden picket fence with an opening at the front, stepping stones, white flower bushes, one tree, small flower pots.
- Right of the cottage: a cafe with a flat roof with small vents, three small upper windows with flower boxes, a green striped awning, a green side banner with a white coffee cup, shop windows, a brown door, two round tables with chairs, a small wooden stall, a small blackboard, flower bushes.
- A long clipped hedge follows the river and the canal in an L shape.
- Lower right corner: a stone footbridge with low walls, cut by the edges. Right edge: a thin strip of the next garden with a wooden fence. Bottom edge: three tree tops.
- Between all of this: light beige square paving with kerbs.
```

### 네 번째: 6번 — 분수 광장

- 같은 채팅 · 첨부: ① [tile_6.jpg](town-map-tiles/tile_6.jpg) ② 받아 둔 `5.png`
- 받으면 볼 것: 분수, 벤치 4개와 가로등 4개, 오른쪽 위 돌집 문, 횡단보도 3개
- 저장: `6.png`

```text
Generate an image. Two pictures are attached to this message. The first one is Image 1: a blurry, low-resolution crop of a top-down RPG town map. The second one is Image 2: the finished, sharp redraw of a neighbouring crop of the same map. Redraw exactly the crop in Image 1 as a sharp game background in the highest resolution you can make, aspect ratio 4:3, same framing, so that both look drawn by the same artist. This is a clean-up of an existing picture, not a new design.

IMAGE 2 IS ONLY THE STYLE REFERENCE: match its outline thickness, colours, brightness, light and amount of detail. Do not copy its layout, buildings or roads into this picture. Where the same object is visible in both pictures, draw it the same way as in Image 2.

LAYOUT (most important): keep everything in exactly the same position, size and shape as in Image 1. Every building, door, window, fence, hedge, tree, path, kerb, crosswalk and road line must line up with Image 1 if the two pictures are laid on top of each other. Do not move, add, remove, resize or rotate anything. Do not zoom, crop, shift or extend the picture. Things cut off by the edge stay cut off at the same place. Keep the same number of doors, windows, trees, benches, lamps and crosswalk stripes.

STYLE: the same art style as Image 1, only sharper: clean 2D game-map art for a cozy pixel-art RPG, the same high camera angle, crisp dark-brown outlines of even thickness, flat colours with 3-4 cel-shaded tones per material, light from the upper left, the same colours as Image 1. No blur, no soft focus, no painterly strokes, no noise, no JPEG artifacts, no gradients, no depth of field, no darker edges.

DETAIL: draw each small thing as a clear, readable shape instead of a smudge: single flowers with petals and leaves, bricks, roof tiles, planks, window frames, stepping stones, leaf clusters. Plain surfaces (asphalt, pavement, walls, water) stay clean and flat; the thin square lines of the beige pavement stay evenly spaced. Daylight. No people, no animals, no vehicles. No text and no letters: signs stay blank or keep the same simple picture. No frame around the picture.

WHAT IS IN THIS PICTURE:
- Top left: the lower part of a hedged park garden: tree trunks with dark shadows on the grass, round bushes with small flowers, an opening in the hedge. In front of the hedge: two wooden benches (the left one cut by the edge), a black street lamp, two grey waste bins.
- Top right: the lower front of a sandstone house: a wooden door with steps, a three-part window, a potted plant, a path of flat stones, a small tree, a low wooden fence with a small picture sign on it (no letters).
- Upper middle: a horizontal grey road with a white dashed centre line, stop lines, two zebra crosswalks and a round manhole cover in the middle of the junction.
- Left: a second road runs from the junction straight down to the bottom edge, with a third zebra crosswalk, a stop line, a dashed centre line and a manhole cover at the bottom edge. Yellow tactile paving at the four pavement corners of the junction.
- Centre right: a round plaza with paving stones laid in rings and, in its middle, a round two-tier stone fountain with jets of water. Four wooden benches face the fountain. Two black street lamps with two lanterns each stand at the top of the plaza, two black street lamps with one lantern each at the bottom.
- Around the plaza: four corner beds with clipped hedges, conifers, round trees and small white flowers.
- Left edge: the right end of a house garden: part of a brown tiled roof, a wooden fence, a vegetable patch, a hedge; below it the end of a canal with a rocky bank.
- Bottom: the upper part of a cream house with a red roof, a skylight and a wooden balcony, and the upper part of a white house with a dark-blue roof, a skylight and a chimney, both cut by the bottom edge; wooden fences and small trees beside them.
- Between all of this: light beige square paving with kerbs.
```

### 다섯 번째: 8번 — 다리 · 남쪽 공원

- 같은 채팅 · 첨부: ① [tile_8.jpg](town-map-tiles/tile_8.jpg) ② 받아 둔 `5.png`
- 받으면 볼 것: 다리, 횡단보도 3개, 공원 나무 울타리와 산울타리, 모랫길
- 저장: `8.png`

```text
Generate an image. Two pictures are attached to this message. The first one is Image 1: a blurry, low-resolution crop of a top-down RPG town map. The second one is Image 2: the finished, sharp redraw of a neighbouring crop of the same map. Redraw exactly the crop in Image 1 as a sharp game background in the highest resolution you can make, aspect ratio 4:3, same framing, so that both look drawn by the same artist. This is a clean-up of an existing picture, not a new design.

IMAGE 2 IS ONLY THE STYLE REFERENCE: match its outline thickness, colours, brightness, light and amount of detail. Do not copy its layout, buildings or roads into this picture. Where the same object is visible in both pictures, draw it the same way as in Image 2.

LAYOUT (most important): keep everything in exactly the same position, size and shape as in Image 1. Every building, door, window, fence, hedge, tree, path, kerb, crosswalk and road line must line up with Image 1 if the two pictures are laid on top of each other. Do not move, add, remove, resize or rotate anything. Do not zoom, crop, shift or extend the picture. Things cut off by the edge stay cut off at the same place. Keep the same number of doors, windows, trees, benches, lamps and crosswalk stripes.

STYLE: the same art style as Image 1, only sharper: clean 2D game-map art for a cozy pixel-art RPG, the same high camera angle, crisp dark-brown outlines of even thickness, flat colours with 3-4 cel-shaded tones per material, light from the upper left, the same colours as Image 1. No blur, no soft focus, no painterly strokes, no noise, no JPEG artifacts, no gradients, no depth of field, no darker edges.

DETAIL: draw each small thing as a clear, readable shape instead of a smudge: single flowers with petals and leaves, bricks, roof tiles, planks, window frames, stepping stones, leaf clusters. Plain surfaces (asphalt, pavement, walls, water) stay clean and flat; the thin square lines of the beige pavement stay evenly spaced. Daylight. No people, no animals, no vehicles. No text and no letters: signs stay blank or keep the same simple picture. No frame around the picture.

WHAT IS IN THIS PICTURE:
- Top left: a cafe terrace: two round tables with chairs, flower bushes, a brown door, a small blackboard.
- Top middle: the lower part of a house garden: a wooden flower box, stepping stones, the bottom of a wooden door with a step, a square vegetable patch, a wooden picket fence with an opening.
- Below them: two long clipped hedges, then a canal with blue water and a rocky upper bank. A stone footbridge with low walls crosses the canal left of the centre.
- South of the canal: a strip of grass with three round trees, small wild flowers, a small grey stone, and four stone planter boxes with orange or white flowers (the left one cut by the edge).
- Right: a grey road runs straight down with a white dashed centre line and a round manhole cover and meets a horizontal grey road with a dashed centre line. Three zebra crosswalks at the junction, yellow tactile paving at the two upper pavement corners.
- Right edge: the corner of a hedged flower bed, a small conifer, a wooden fence, the edge of a house with a red roof.
- Bottom, along the upper edge of a park, from left to right: a clipped hedge, a small light-grey bin above a dark-grey bin, four recycling bins in a row (dark grey, green, yellow, blue, each with a white recycling symbol), a black street lamp, a low wooden fence, a long clipped hedge, two wooden benches with a small narrow post between them.
- In the park: round trees, one round bush, a winding sandy path, a small separate sandy patch, a patch of longer, darker grass, small wild flowers, and a play set with a yellow slide, swings and a ladder, cut by the bottom edge.
```

### 여섯 번째: 1번 — 강 · 주차장 · 가게

- 같은 채팅 · 첨부: ① [tile_1.jpg](town-map-tiles/tile_1.jpg) ② 받아 둔 `5.png`
- 받으면 볼 것: 왼쪽 아래 다리, 가게 문, 병원 입구, 횡단보도 2개(가게 왼쪽 위의 짧은 것 포함), 산울타리 사이의 틈
- 저장: `1.png`

```text
Generate an image. Two pictures are attached to this message. The first one is Image 1: a blurry, low-resolution crop of a top-down RPG town map. The second one is Image 2: the finished, sharp redraw of a neighbouring crop of the same map. Redraw exactly the crop in Image 1 as a sharp game background in the highest resolution you can make, aspect ratio 4:3, same framing, so that both look drawn by the same artist. This is a clean-up of an existing picture, not a new design.

IMAGE 2 IS ONLY THE STYLE REFERENCE: match its outline thickness, colours, brightness, light and amount of detail. Do not copy its layout, buildings or roads into this picture. Where the same object is visible in both pictures, draw it the same way as in Image 2.

LAYOUT (most important): keep everything in exactly the same position, size and shape as in Image 1. Every building, door, window, fence, hedge, tree, path, kerb, crosswalk and road line must line up with Image 1 if the two pictures are laid on top of each other. Do not move, add, remove, resize or rotate anything. Do not zoom, crop, shift or extend the picture. Things cut off by the edge stay cut off at the same place. Keep the same number of doors, windows, trees, benches, lamps and crosswalk stripes.

STYLE: the same art style as Image 1, only sharper: clean 2D game-map art for a cozy pixel-art RPG, the same high camera angle, crisp dark-brown outlines of even thickness, flat colours with 3-4 cel-shaded tones per material, light from the upper left, the same colours as Image 1. No blur, no soft focus, no painterly strokes, no noise, no JPEG artifacts, no gradients, no depth of field, no darker edges.

DETAIL: draw each small thing as a clear, readable shape instead of a smudge: single flowers with petals and leaves, bricks, roof tiles, planks, window frames, stepping stones, leaf clusters. Plain surfaces (asphalt, pavement, walls, water) stay clean and flat; the thin square lines of the beige pavement stay evenly spaced. Daylight. No people, no animals, no vehicles. No text and no letters: signs stay blank or keep the same simple picture. No frame around the picture.

WHAT IS IN THIS PICTURE:
- Left: a straight river with blue water runs from the top edge down to a light stone bridge at the lower left. The banks have a narrow edge of earth and stones. On the left bank: a column of round trees, bushes and small wild flowers. On the right bank: grass with a sandy path, and two tall, narrow clipped hedges with a gap between them, beside the pavement.
- Middle: a vertical grey road with a white dashed centre line, a stop line and a zebra crosswalk at its lower end; a grey street lamp with a curved arm on the left pavement, a traffic light hanging from a curved arm on the right, a small round blue road sign; yellow tactile paving at the pavement corners.
- Top middle: a narrow strip of grass and pavement with a thin grey guard rail and a tall cypress tree.
- Top right: a lawn with three big round trees and two wooden benches, forest trees behind it, a second tall cypress tree; below it a grey asphalt yard with two parking bays marked by white lines.
- Right edge: the left half of a light-blue hospital: grey flat roofs, a red cross cut by the edge, two rows of small windows, a blank white sign above the entrance, a clipped hedge, a wooden bench, a thin yellow line on the ground.
- Where the yard meets the vertical road, above the left corner of the shop: a short zebra crosswalk with two thin grey traffic-light poles and one small dark bin at its lower end. This spot is smudged in Image 1; draw it cleanly at the same place.
- Lower right: a beige shop with a flat roof with a small vent, a beige-and-white striped awning, two shop windows with flower boxes, a double glass door, one potted bush on each side; a silver guard rail to the right of its roof; light beige square paving around it.
- Bottom: a horizontal grey road with a stop line and a white dashed centre line. The stone bridge carries this road over the river and is cut by the bottom edge.
```

### 일곱 번째: 3번 — 벽돌집 · 숲

- 같은 채팅 · 첨부: ① [tile_3.jpg](town-map-tiles/tile_3.jpg) ② 받아 둔 `5.png`
- 받으면 볼 것: 빨간 지붕 집 문, 벽돌집 파란 문, 돌집 문, 울타리가 트인 곳, 공원 입구, 횡단보도 2개
- 저장: `3.png`

```text
Generate an image. Two pictures are attached to this message. The first one is Image 1: a blurry, low-resolution crop of a top-down RPG town map. The second one is Image 2: the finished, sharp redraw of a neighbouring crop of the same map. Redraw exactly the crop in Image 1 as a sharp game background in the highest resolution you can make, aspect ratio 4:3, same framing, so that both look drawn by the same artist. This is a clean-up of an existing picture, not a new design.

IMAGE 2 IS ONLY THE STYLE REFERENCE: match its outline thickness, colours, brightness, light and amount of detail. Do not copy its layout, buildings or roads into this picture. Where the same object is visible in both pictures, draw it the same way as in Image 2.

LAYOUT (most important): keep everything in exactly the same position, size and shape as in Image 1. Every building, door, window, fence, hedge, tree, path, kerb, crosswalk and road line must line up with Image 1 if the two pictures are laid on top of each other. Do not move, add, remove, resize or rotate anything. Do not zoom, crop, shift or extend the picture. Things cut off by the edge stay cut off at the same place. Keep the same number of doors, windows, trees, benches, lamps and crosswalk stripes.

STYLE: the same art style as Image 1, only sharper: clean 2D game-map art for a cozy pixel-art RPG, the same high camera angle, crisp dark-brown outlines of even thickness, flat colours with 3-4 cel-shaded tones per material, light from the upper left, the same colours as Image 1. No blur, no soft focus, no painterly strokes, no noise, no JPEG artifacts, no gradients, no depth of field, no darker edges.

DETAIL: draw each small thing as a clear, readable shape instead of a smudge: single flowers with petals and leaves, bricks, roof tiles, planks, window frames, stepping stones, leaf clusters. Plain surfaces (asphalt, pavement, walls, water) stay clean and flat; the thin square lines of the beige pavement stay evenly spaced. Daylight. No people, no animals, no vehicles. No text and no letters: signs stay blank or keep the same simple picture. No frame around the picture.

WHAT IS IN THIS PICTURE:
- Top edge and right edge: dense forest trees.
- Top left: a cream cottage with a steep red tiled roof and a chimney, shuttered windows, a wooden door with steps under a small tiled porch roof, flower boxes, and a lower wing with an arched wooden door. Its garden: a wooden picket fence with an opening at the front, stepping stones, a small tree, flower bushes, and raised wooden garden beds at the right.
- A beige paved path runs down between this garden and the next house.
- Top right: a two-storey red-brick house: a flat grey-beige roof with a small vent, a dark-red tiled roof part on the right with a small skylight, square windows, a blue door with steps under a small white canopy, and a right wing with a gable, a wide window and a clipped hedge in a box. In front of it: a short wooden fence, flower pots, a path of flat stones.
- Below the brick house: a sandy patch and a small white notice board on wooden legs, showing only a simple blue picture (no letters).
- Lower right: a low sandstone house with a flat L-shaped roof, a wooden door with steps, two small wall lamps, a three-part window, a potted plant, a path of flat stones, a narrow hedge, a small tree, and a low wooden fence with a small picture sign on it (no letters).
- Lower left: the right part of a park garden inside a clipped hedge with an opening at the bottom: four round trees with dark shadows on the grass, round bushes with small flowers. In front of the hedge: two wooden benches (the left one cut by the edge), a black street lamp, two grey waste bins.
- Bottom: a horizontal grey road with a white dashed centre line, stop lines, two zebra crosswalks and a round manhole cover; two patches of yellow tactile paving on the pavement above it. At the bottom edge: the tops of two black street lamps with two lanterns each, and three tree tips.
- Between all of this: wide light beige square paving with kerbs.
```

### 여덟 번째: 7번 — 이끼 지붕 집

- 같은 채팅 · 첨부: ① [tile_7.jpg](town-map-tiles/tile_7.jpg) ② 받아 둔 `5.png`
- 받으면 볼 것: 이끼 지붕 집 문, 오른쪽 울타리가 트인 곳, 오른쪽 다리, 도로가 꺾이는 모퉁이
- 저장: `7.png`

```text
Generate an image. Two pictures are attached to this message. The first one is Image 1: a blurry, low-resolution crop of a top-down RPG town map. The second one is Image 2: the finished, sharp redraw of a neighbouring crop of the same map. Redraw exactly the crop in Image 1 as a sharp game background in the highest resolution you can make, aspect ratio 4:3, same framing, so that both look drawn by the same artist. This is a clean-up of an existing picture, not a new design.

IMAGE 2 IS ONLY THE STYLE REFERENCE: match its outline thickness, colours, brightness, light and amount of detail. Do not copy its layout, buildings or roads into this picture. Where the same object is visible in both pictures, draw it the same way as in Image 2.

LAYOUT (most important): keep everything in exactly the same position, size and shape as in Image 1. Every building, door, window, fence, hedge, tree, path, kerb, crosswalk and road line must line up with Image 1 if the two pictures are laid on top of each other. Do not move, add, remove, resize or rotate anything. Do not zoom, crop, shift or extend the picture. Things cut off by the edge stay cut off at the same place. Keep the same number of doors, windows, trees, benches, lamps and crosswalk stripes.

STYLE: the same art style as Image 1, only sharper: clean 2D game-map art for a cozy pixel-art RPG, the same high camera angle, crisp dark-brown outlines of even thickness, flat colours with 3-4 cel-shaded tones per material, light from the upper left, the same colours as Image 1. No blur, no soft focus, no painterly strokes, no noise, no JPEG artifacts, no gradients, no depth of field, no darker edges.

DETAIL: draw each small thing as a clear, readable shape instead of a smudge: single flowers with petals and leaves, bricks, roof tiles, planks, window frames, stepping stones, leaf clusters. Plain surfaces (asphalt, pavement, walls, water) stay clean and flat; the thin square lines of the beige pavement stay evenly spaced. Daylight. No people, no animals, no vehicles. No text and no letters: signs stay blank or keep the same simple picture. No frame around the picture.

WHAT IS IN THIS PICTURE:
- Top left: a river with blue water comes down from the top edge and joins a wide canal that crosses the picture from left to right. The upper banks have an edge of stones; one round tree on the grass at the far left.
- Top middle and right: a long clipped hedge in an L shape along the river and the canal; behind it the lower part of a cottage garden (white flower bushes, stepping stones, a wooden picket fence with an opening) and a cafe terrace (two round tables with chairs, flower bushes, a brown door, a small blackboard).
- Right: a stone footbridge with low walls over the canal, cut by the right edge.
- Below the canal: grass with three round trees, a sandy patch, small wild flowers, and two stone planter boxes beside the pavement, one with orange flowers and one with white flowers.
- Lower left: a small old cottage with a steep, mossy brown-green shingle roof and a small chimney, white walls with brown timber beams, a wooden door with a step, two small dark windows, flower beds, a wooden barrel against its right wall.
- Its garden: overgrown with wild flowers and tall grass, a laundry line with white and blue cloths between two wooden posts, a row of stepping stones leading to an opening in the right fence, an old wooden fence, round trees along the left and bottom edges.
- Lower right: a grey road comes in from the right edge, turns a corner and runs down to the bottom edge; a white dashed centre line on the horizontal part, a round manhole cover on the vertical part; beige pavement with rounded kerbs on both sides.
- Inside the corner: a park with a clipped hedge in an L shape, a small light-grey bin above a dark-grey bin, four recycling bins in a row (dark grey, green, yellow, blue, each with a white recycling symbol), a black street lamp, a low wooden fence, a sandy path and two round trees.
```

### 아홉 번째: 9번 — 빨간 지붕 집 · 남색 지붕 집

- 같은 채팅 · 첨부: ① [tile_9.jpg](town-map-tiles/tile_9.jpg) ② 받아 둔 `5.png`
- 받으면 볼 것: 두 집의 문, 차고 두 개와 진입로, 울타리가 트인 곳, 공원 모랫길 입구, 횡단보도 3개
- 저장: `9.png`

```text
Generate an image. Two pictures are attached to this message. The first one is Image 1: a blurry, low-resolution crop of a top-down RPG town map. The second one is Image 2: the finished, sharp redraw of a neighbouring crop of the same map. Redraw exactly the crop in Image 1 as a sharp game background in the highest resolution you can make, aspect ratio 4:3, same framing, so that both look drawn by the same artist. This is a clean-up of an existing picture, not a new design.

IMAGE 2 IS ONLY THE STYLE REFERENCE: match its outline thickness, colours, brightness, light and amount of detail. Do not copy its layout, buildings or roads into this picture. Where the same object is visible in both pictures, draw it the same way as in Image 2.

LAYOUT (most important): keep everything in exactly the same position, size and shape as in Image 1. Every building, door, window, fence, hedge, tree, path, kerb, crosswalk and road line must line up with Image 1 if the two pictures are laid on top of each other. Do not move, add, remove, resize or rotate anything. Do not zoom, crop, shift or extend the picture. Things cut off by the edge stay cut off at the same place. Keep the same number of doors, windows, trees, benches, lamps and crosswalk stripes.

STYLE: the same art style as Image 1, only sharper: clean 2D game-map art for a cozy pixel-art RPG, the same high camera angle, crisp dark-brown outlines of even thickness, flat colours with 3-4 cel-shaded tones per material, light from the upper left, the same colours as Image 1. No blur, no soft focus, no painterly strokes, no noise, no JPEG artifacts, no gradients, no depth of field, no darker edges.

DETAIL: draw each small thing as a clear, readable shape instead of a smudge: single flowers with petals and leaves, bricks, roof tiles, planks, window frames, stepping stones, leaf clusters. Plain surfaces (asphalt, pavement, walls, water) stay clean and flat; the thin square lines of the beige pavement stay evenly spaced. Daylight. No people, no animals, no vehicles except the grey car in the garage. No text and no letters: signs stay blank or keep the same simple picture. No frame around the picture.

WHAT IS IN THIS PICTURE:
- Top middle: the lower half of a round plaza with paving stones laid in rings and the base of a round stone fountain, cut by the top edge; two wooden benches facing the fountain; two black street lamps with one lantern each; two corner beds with clipped hedges, conifers, a round tree and small white flowers.
- Left: the right end of a house garden with a vegetable patch and a wooden fence, a hedge, the end of a canal with a rocky bank, one round tree. A grey road runs straight down with a white dashed centre line and a round manhole cover and meets a horizontal grey road with a stop line and a dashed centre line. Three zebra crosswalks at the junction, yellow tactile paving at the two upper pavement corners.
- Centre: a cream two-storey house with a red roof and a skylight, a wooden balcony, large windows, a wooden door with steps, potted plants, and an open garage with a grey car seen from the front. In front of it: a grey driveway, stepping stones, a red mailbox, a brown picket fence.
- Right of it: a white two-storey house with a dark-blue roof, a skylight and a chimney, a wooden door with steps under a small blue porch roof, a closed grey garage shutter, a clipped hedge in a box. In front of it: a grey driveway, stepping stones, a dark mailbox, a flower pot, a white picket fence.
- The pale see-through star on the horizontal road is not part of the town. Draw plain asphalt and the dashed centre line there.
- Bottom: a park with clipped hedges, round trees, one round bush and small wild flowers. A sandy path leads down from the pavement between two black street lamps, two narrow hedges and two benches seen from the side. At the left: two wooden benches with a small narrow post between them, and a play set with a yellow slide, swings and a ladder, cut by the bottom edge.
- Between all of this: light beige square paving with kerbs.
```

## 한 장으로 끝내는 방법

지도 전체를 한 번에 그리면 이음새가 없고 붙일 일도 없다. 대신 **4K로 받을 수 있을 때만** 쓸모가 있다.
2K로 받으면 지도 전체가 폭 2400px쯤이라 게임 화면에서 다시 2.4배로 늘어난다. 물건이 많아 작은 것이 빠지거나 옮겨지기도 쉽다.

시험 삼아 한 번 해 보고 **받은 그림의 폭이 4000px을 넘고 배치가 그대로면** 아홉 장은 하지 않아도 된다. 아니면 위의 아홉 장으로 한다.

- 새 채팅 · 첨부: [bg_town_2000.webp](../../DoctorPlant/assets/_archive/bg_town_2000.webp) 한 장 (2000x1500 원본)
- 저장: `ymy작업/맵 조각/전체.png`

```text
Generate an image. Make it in 4K. The attached picture is Image 1: a blurry, low-resolution top-down RPG town map. Redraw the whole map as a sharp game background in the highest resolution you can make, aspect ratio 4:3, same framing. This is a clean-up of an existing picture, not a new design.

LAYOUT (most important): keep everything in exactly the same position, size and shape as in Image 1. Every building, door, window, fence, hedge, tree, path, kerb, crosswalk and road line must line up with Image 1 if the two pictures are laid on top of each other. Do not move, add, remove, resize or rotate anything. Do not zoom, crop, shift or extend the picture. Things cut off by the edge stay cut off at the same place. Keep the same number of doors, windows, trees, benches, lamps and crosswalk stripes.

STYLE: the same art style as Image 1, only sharper: clean 2D game-map art for a cozy pixel-art RPG, the same high camera angle, crisp dark-brown outlines of even thickness, flat colours with 3-4 cel-shaded tones per material, light from the upper left, the same colours as Image 1. No blur, no soft focus, no painterly strokes, no noise, no JPEG artifacts, no gradients, no depth of field, no darker edges.

DETAIL: draw each small thing as a clear, readable shape instead of a smudge: single flowers with petals and leaves, bricks, roof tiles, planks, window frames, stepping stones, leaf clusters. Plain surfaces (asphalt, pavement, walls, water) stay clean and flat; the thin square lines of the beige pavement stay evenly spaced. Daylight. No people, no animals, no vehicles except the grey car in the garage. No text and no letters: signs stay blank or keep the same simple picture. No frame around the picture.

WHAT IS IN THIS PICTURE:
- Top left: a straight river with grassy banks and trees, a sandy path, two tall narrow clipped hedges, a vertical grey road.
- Top middle: a light-blue hospital with a red cross, a blank white sign and a glass entrance; a grey asphalt yard with two parking bays; benches and tall cypress trees; below the yard a beige shop with a striped awning.
- Top right: a cream cottage with a red tiled roof and a garden, a red-brick house with a blue door, a small white notice board with a simple blue picture, a low sandstone house with a flat roof, dense forest along the top and right edges.
- Between them: a park garden inside a clipped hedge, with round trees, round flower bushes, benches, black street lamps and waste bins.
- Across the middle: a horizontal grey road that passes over a stone arch bridge at the left, with zebra crosswalks and a manhole cover at the junction; a second road runs down from that junction to a second horizontal road.
- Middle left: the river joins a wide canal; a long L-shaped hedge; a small cream cottage with a red tiled roof; a cafe with a green awning, a green banner with a white coffee cup and two round tables.
- Centre: a half-timbered house with a dark-brown roof and a lower annex, a garden with stepping stones, a vegetable patch and a wooden fence; below it two long hedges and a stone footbridge over the canal.
- Middle right: a round plaza with a two-tier fountain, four benches, four black street lamps and four corner beds with hedges and trees.
- Bottom left: a small old cottage with a mossy roof, an overgrown flower garden and a laundry line; a road that turns a corner.
- Bottom middle: trees and planter boxes south of the canal, a horizontal road with zebra crosswalks, a park with four recycling bins (dark grey, green, yellow, blue), benches, sandy paths and a play set with a yellow slide and swings.
- Bottom right: a cream house with a red roof, a balcony and a grey car in an open garage; a white house with a dark-blue roof and a white picket fence; a park with a sandy path between two black street lamps.
- The pale see-through star on the road at the lower right is not part of the town. Draw plain asphalt and the dashed centre line there.
```

## 크기

게임에서 1:1로 보이려면 지도 전체의 폭이 5760px이어야 한다. 받은 그림의 폭(파일 속성 → 자세히)으로 어느 쪽인지 알 수 있다.

| 받은 그림 | 붙인 지도의 폭 | 게임 화면에서 |
|---|---|---|
| 아홉 장, 한 장의 폭 약 2400px (2K) | 약 5450px | 1.06배로 늘어난다. 거의 1:1이라 이것이 목표다 |
| 아홉 장, 한 장의 폭 약 1200px (1K) | 약 2730px | 2.1배로 늘어난다. 쓸 수는 있지만 Claude가 한 번 더 키워야 한다 |
| 한 장 전체, 폭 약 4800px (4K) | 약 4800px | 1.2배로 늘어난다. 충분하다 |
| 한 장 전체, 폭 약 2400px (2K) | 약 2400px | 2.4배로 늘어난다. 권하지 않는다 |

- 제미나이 앱 도움말의 표에는 내려받는 크기가 요금제가 없으면 1K, AI Plus · Pro · Ultra면 2K로 적혀 있다. 4K는 그 표에 없다.
  유료인데도 1K로 받아진다는 [사용자 글](https://support.google.com/gemini/thread/468393472/gemini-pro-images-are-only-downloading-at-1k-resolution-instead-of-2k?hl=en)도 있으니, 5번을 받은 뒤 폭부터 확인한다.
- 구글 개발자 문서에는 Nano Banana Pro가 1K · 2K · 4K(약 100만 · 400만 · 1600만 화소)를 만들 수 있고 4K는 아직 미리보기 기능이라고 적혀 있다.
  Nano Banana 2도 4K까지 된다는 보도가 있다. 모델이 할 수 있는 크기이지, 앱에서 그 크기로 받아진다는 뜻은 아니다.
- "더 크게"라는 지시는 잘 안 통하는 편이다. 1K로만 받아지면 크기를 바꾸려 애쓰지 말고 그대로 아홉 장을 끝낸다.

출처(2026-12-28 검색 결과로 확인. 페이지 내용은 바뀔 수 있다): [Gemini 앱 도움말](https://support.google.com/gemini/answer/14286560) ·
[Google Cloud 문서 (Nano Banana Pro)](https://docs.cloud.google.com/gemini-enterprise-agent-platform/models/gemini/3-pro-image) ·
[Android Authority (Nano Banana 2)](https://www.androidauthority.com/google-gemini-nano-banana-2-3644579/)

## 받은 다음에 Claude가 하는 일

1. 겹친 곳(가로 320 · 세로 240px, 원본 기준)을 맞추고 도로 · 물 · 보도처럼 단순한 곳을 따라 이어 붙인다.
2. 조각끼리 색과 밝기를 맞춘다.
3. `DoctorPlant/assets/backgrounds/bg_town.webp`를 바꾸고, 앞에 서는 나무 · 가로등 같은 소품도 새 그림에서 다시 나오게 한다.
4. 문과 다리 앞에 서 보고, 조각이 만나는 곳을 화면으로 확인한다.
