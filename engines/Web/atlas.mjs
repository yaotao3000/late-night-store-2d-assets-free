// Coordinates are top-left pixel regions in the selected atlas scale.
export function drawSprite(context, image, atlas, id, footX, footY, zoom = 1) {
  const { x, y, w, h } = atlas.frames[id].frame;
  const scale = zoom / Number(atlas.meta.scale);
  context.drawImage(image, x, y, w, h, footX - w * scale / 2, footY - h * scale, w * scale, h * scale);
}
