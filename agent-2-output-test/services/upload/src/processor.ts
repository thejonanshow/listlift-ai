import sharp from 'sharp';

export const processImage = async (imageBuffer: Buffer) => {
  const thumbnail = await sharp(imageBuffer)
    .resize(300, 300)
    .toFormat('jpeg')
    .toBuffer();
  return thumbnail;
};
