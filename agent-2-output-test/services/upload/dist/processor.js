"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.processImage = void 0;
const sharp_1 = __importDefault(require("sharp"));
const processImage = async (imageBuffer) => {
    const thumbnail = await (0, sharp_1.default)(imageBuffer)
        .resize(300, 300)
        .toFormat('jpeg')
        .toBuffer();
    return thumbnail;
};
exports.processImage = processImage;
//# sourceMappingURL=processor.js.map