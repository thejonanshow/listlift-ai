"use strict";
/**
 * Environment Loader Utility
 * Centralized environment variable management for all services
 */
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.env = void 0;
const dotenv_1 = require("dotenv");
const path_1 = __importDefault(require("path"));
class EnvironmentLoader {
    constructor() {
        this.loaded = false;
        this.config = {};
        this.loadEnvironment();
    }
    loadEnvironment() {
        if (this.loaded)
            return;
        // Try to find the root .env file
        const rootEnvPath = this.findRootEnvFile();
        if (rootEnvPath) {
            (0, dotenv_1.config)({ path: rootEnvPath });
        }
        else {
            // Fallback to local .env
            (0, dotenv_1.config)();
        }
        this.parseEnvironment();
        this.loaded = true;
    }
    findRootEnvFile() {
        let currentDir = process.cwd();
        const maxDepth = 10; // Prevent infinite loops
        let depth = 0;
        while (depth < maxDepth) {
            const envPath = path_1.default.join(currentDir, '.env');
            if (require('fs').existsSync(envPath)) {
                return envPath;
            }
            const parentDir = path_1.default.dirname(currentDir);
            if (parentDir === currentDir) {
                break; // Reached root
            }
            currentDir = parentDir;
            depth++;
        }
        return null;
    }
    parseEnvironment() {
        // Core system
        this.config.NODE_ENV = process.env.NODE_ENV || 'development';
        this.config.DEBUG = process.env.DEBUG === 'true';
        this.config.LOG_LEVEL = process.env.LOG_LEVEL || 'info';
        // Database
        this.config.DB_USER = process.env.DB_USER || '';
        this.config.DB_HOST = process.env.DB_HOST || 'localhost';
        this.config.DB_NAME = process.env.DB_NAME || '';
        this.config.DB_PASSWORD = process.env.DB_PASSWORD || '';
        this.config.DB_PORT = parseInt(process.env.DB_PORT || '5432');
        this.config.DATABASE_URL = process.env.DATABASE_URL;
        // Redis
        this.config.REDIS_URL = process.env.REDIS_URL || 'redis://localhost:6379';
        // Service ports
        this.config.UPLOAD_SERVICE_PORT = parseInt(process.env.UPLOAD_SERVICE_PORT || '3001');
        this.config.VISION_SERVICE_PORT = parseInt(process.env.VISION_SERVICE_PORT || '3003');
        this.config.LLM_SERVICE_PORT = parseInt(process.env.LLM_SERVICE_PORT || '3004');
        this.config.ORCHESTRATOR_SERVICE_PORT = parseInt(process.env.ORCHESTRATOR_SERVICE_PORT || '3005');
        this.config.LISTING_SERVICE_PORT = parseInt(process.env.LISTING_SERVICE_PORT || '3006');
        this.config.FRONTEND_PORT = parseInt(process.env.FRONTEND_PORT || '3000');
        // Service URLs
        this.config.UPLOAD_SERVICE_URL = process.env.UPLOAD_SERVICE_URL || `http://upload-service:${this.config.UPLOAD_SERVICE_PORT}`;
        this.config.VISION_SERVICE_URL = process.env.VISION_SERVICE_URL || `http://vision-service:${this.config.VISION_SERVICE_PORT}`;
        this.config.LLM_SERVICE_URL = process.env.LLM_SERVICE_URL || `http://llm-service:${this.config.LLM_SERVICE_PORT}`;
        this.config.ORCHESTRATOR_SERVICE_URL = process.env.ORCHESTRATOR_SERVICE_URL || `http://orchestrator-service:${this.config.ORCHESTRATOR_SERVICE_PORT}`;
        this.config.LISTING_SERVICE_URL = process.env.LISTING_SERVICE_URL || `http://listing-service:${this.config.LISTING_SERVICE_PORT}`;
        // External API URLs
        this.config.NEXT_PUBLIC_API_URL = process.env.NEXT_PUBLIC_API_URL || `http://localhost:${this.config.UPLOAD_SERVICE_PORT}`;
        this.config.NEXT_PUBLIC_ORCHESTRATOR_URL = process.env.NEXT_PUBLIC_ORCHESTRATOR_URL || `http://localhost:${this.config.ORCHESTRATOR_SERVICE_PORT}`;
        this.config.NEXT_PUBLIC_VISION_URL = process.env.NEXT_PUBLIC_VISION_URL || `http://localhost:${this.config.VISION_SERVICE_PORT}`;
        this.config.NEXT_PUBLIC_LLM_URL = process.env.NEXT_PUBLIC_LLM_URL || `http://localhost:${this.config.LLM_SERVICE_PORT}`;
        this.config.NEXT_PUBLIC_LISTING_URL = process.env.NEXT_PUBLIC_LISTING_URL || `http://localhost:${this.config.LISTING_SERVICE_PORT}`;
        // AI/LLM APIs
        this.config.ANTHROPIC_API_KEY = process.env.ANTHROPIC_API_KEY;
        this.config.GEMINI_API_KEY = process.env.GEMINI_API_KEY;
        this.config.GROQ_API_KEY = process.env.GROQ_API_KEY;
        this.config.TOGETHER_AI_API_KEY = process.env.TOGETHER_AI_API_KEY;
        this.config.HUGGINGFACE_TOKEN = process.env.HUGGINGFACE_TOKEN;
        // Vision APIs
        this.config.GOOGLE_CLOUD_PROJECT_ID = process.env.GOOGLE_CLOUD_PROJECT_ID;
        this.config.AZURE_VISION_KEY = process.env.AZURE_VISION_KEY;
        this.config.AWS_ACCESS_KEY_ID = process.env.AWS_ACCESS_KEY_ID;
        this.config.AWS_SECRET_ACCESS_KEY = process.env.AWS_SECRET_ACCESS_KEY;
        this.config.AWS_REGION = process.env.AWS_REGION || 'us-east-1';
        // Image Storage
        this.config.CLOUDINARY_CLOUD_NAME = process.env.CLOUDINARY_CLOUD_NAME;
        this.config.CLOUDINARY_API_KEY = process.env.CLOUDINARY_API_KEY;
        this.config.CLOUDINARY_API_SECRET = process.env.CLOUDINARY_API_SECRET;
        this.config.IMAGEKIT_PUBLIC_KEY = process.env.IMAGEKIT_PUBLIC_KEY;
        this.config.IMAGEKIT_PRIVATE_KEY = process.env.IMAGEKIT_PRIVATE_KEY;
        this.config.IMAGEKIT_URL_ENDPOINT = process.env.IMAGEKIT_URL_ENDPOINT;
        // Marketplace APIs
        this.config.EBAY_APP_ID = process.env.EBAY_APP_ID;
        this.config.EBAY_CERT_ID = process.env.EBAY_CERT_ID;
        this.config.EBAY_DEV_ID = process.env.EBAY_DEV_ID;
        this.config.FACEBOOK_APP_ID = process.env.FACEBOOK_APP_ID;
        this.config.FACEBOOK_APP_SECRET = process.env.FACEBOOK_APP_SECRET;
        // Security
        this.config.JWT_SECRET = process.env.JWT_SECRET;
        this.config.ENCRYPTION_KEY = process.env.ENCRYPTION_KEY;
        // Monitoring
        this.config.SENTRY_DSN = process.env.SENTRY_DSN;
        this.config.DATADOG_API_KEY = process.env.DATADOG_API_KEY;
        // CORS
        this.config.CORS_ORIGIN = process.env.CORS_ORIGIN || 'http://localhost:3000';
        // Development tools
        this.config.RUNLOOP_API_KEY = process.env.RUNLOOP_API_KEY;
    }
    getConfig() {
        return { ...this.config };
    }
    validateRequired(requiredVars) {
        const missing = [];
        for (const varName of requiredVars) {
            const value = this.config[varName];
            if (!value || (typeof value === 'string' && value.startsWith('your_'))) {
                missing.push(varName);
            }
        }
        if (missing.length > 0) {
            throw new Error(`Missing required environment variables: ${missing.join(', ')}`);
        }
    }
    validateServiceConfig(serviceName, requiredVars) {
        try {
            this.validateRequired(requiredVars);
        }
        catch (error) {
            const errorMessage = error instanceof Error ? error.message : String(error);
            throw new Error(`${serviceName} service configuration error: ${errorMessage}`);
        }
    }
    isConfigured(varName) {
        const value = this.config[varName];
        return !!(value && (typeof value !== 'string' || !value.startsWith('your_')));
    }
    getServicePort(serviceName) {
        const portMap = {
            'upload': 'UPLOAD_SERVICE_PORT',
            'vision': 'VISION_SERVICE_PORT',
            'llm': 'LLM_SERVICE_PORT',
            'orchestrator': 'ORCHESTRATOR_SERVICE_PORT',
            'listing': 'LISTING_SERVICE_PORT',
            'frontend': 'FRONTEND_PORT'
        };
        const portKey = portMap[serviceName];
        if (!portKey) {
            throw new Error(`Unknown service: ${serviceName}`);
        }
        const port = this.config[portKey];
        if (typeof port !== 'number') {
            throw new Error(`Invalid port configuration for service: ${serviceName}`);
        }
        return port;
    }
    getServiceUrl(serviceName) {
        const urlMap = {
            'upload': 'UPLOAD_SERVICE_URL',
            'vision': 'VISION_SERVICE_URL',
            'llm': 'LLM_SERVICE_URL',
            'orchestrator': 'ORCHESTRATOR_SERVICE_URL',
            'listing': 'LISTING_SERVICE_URL'
        };
        const urlKey = urlMap[serviceName];
        if (!urlKey) {
            throw new Error(`Unknown service: ${serviceName}`);
        }
        const url = this.config[urlKey];
        if (typeof url !== 'string') {
            throw new Error(`Invalid URL configuration for service: ${serviceName}`);
        }
        return url;
    }
}
// Export singleton instance
exports.env = new EnvironmentLoader();
// Export default
exports.default = exports.env;
//# sourceMappingURL=index.js.map