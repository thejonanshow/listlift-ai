import ImageKit from 'imagekit';

const imageKit = new ImageKit({
  publicKey: process.env.IMAGEKIT_PUBLIC_KEY || '',
  privateKey: process.env.IMAGEKIT_PRIVATE_KEY || '',
  urlEndpoint: process.env.IMAGEKIT_URL_ENDPOINT || '',
});

export const uploadToImageKit = async (imageBuffer: Buffer) => {
  const result = await imageKit.upload({
    file: imageBuffer,
    fileName: 'image.jpg',
  });
  return result.url;
};
