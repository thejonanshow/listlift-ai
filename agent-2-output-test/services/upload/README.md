# ListLift AI - Image Upload Service

This is a microservice for uploading images to Cloudinary or ImageKit. It uses Express.js as the web framework and Sharp for image processing.

## Getting Started

1. Clone the repository: `git clone https://github.com/listlift/listlift-ai-image-upload-service.git`
2. Install dependencies: `npm install`
3. Start the service: `npm start`
4. Upload an image: `curl -X POST -F "image=@/path/to/image.jpg" http://localhost:3001/upload`

## API Endpoints

* `POST /upload`: Upload an image
* `GET /images/:productId`: Get the URL of an uploaded image
* `GET /health`: Health check endpoint

## Environment Variables

* `CLOUDINARY_CLOUD_NAME`: Cloudinary cloud name
* `CLOUDINARY_API_KEY`: Cloudinary API key
* `CLOUDINARY_API_SECRET`: Cloudinary API secret
* `IMAGEKIT_PUBLIC_KEY`: ImageKit public key
* `IMAGEKIT_PRIVATE_KEY`: ImageKit private key
* `IMAGEKIT_URL_ENDPOINT`: ImageKit URL endpoint
* `DB_USER`: PostgreSQL database user
* `DB_HOST`: PostgreSQL database host
* `DB_NAME`: PostgreSQL database name
* `DB_PASSWORD`: PostgreSQL database password
