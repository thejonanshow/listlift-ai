/**
 * Environment Loader Utility
 * Centralized environment variable management for all services
 */
export interface EnvConfig {
    NODE_ENV: string;
    DEBUG: boolean;
    LOG_LEVEL: string;
    DB_USER: string;
    DB_HOST: string;
    DB_NAME: string;
    DB_PASSWORD: string;
    DB_PORT: number;
    DATABASE_URL?: string;
    REDIS_URL: string;
    UPLOAD_SERVICE_PORT: number;
    VISION_SERVICE_PORT: number;
    LLM_SERVICE_PORT: number;
    ORCHESTRATOR_SERVICE_PORT: number;
    LISTING_SERVICE_PORT: number;
    FRONTEND_PORT: number;
    UPLOAD_SERVICE_URL: string;
    VISION_SERVICE_URL: string;
    LLM_SERVICE_URL: string;
    ORCHESTRATOR_SERVICE_URL: string;
    LISTING_SERVICE_URL: string;
    NEXT_PUBLIC_API_URL: string;
    NEXT_PUBLIC_ORCHESTRATOR_URL: string;
    NEXT_PUBLIC_VISION_URL: string;
    NEXT_PUBLIC_LLM_URL: string;
    NEXT_PUBLIC_LISTING_URL: string;
    ANTHROPIC_API_KEY?: string;
    GEMINI_API_KEY?: string;
    GROQ_API_KEY?: string;
    TOGETHER_AI_API_KEY?: string;
    HUGGINGFACE_TOKEN?: string;
    GOOGLE_CLOUD_PROJECT_ID?: string;
    AZURE_VISION_KEY?: string;
    AWS_ACCESS_KEY_ID?: string;
    AWS_SECRET_ACCESS_KEY?: string;
    AWS_REGION?: string;
    CLOUDINARY_CLOUD_NAME?: string;
    CLOUDINARY_API_KEY?: string;
    CLOUDINARY_API_SECRET?: string;
    IMAGEKIT_PUBLIC_KEY?: string;
    IMAGEKIT_PRIVATE_KEY?: string;
    IMAGEKIT_URL_ENDPOINT?: string;
    EBAY_APP_ID?: string;
    EBAY_CERT_ID?: string;
    EBAY_DEV_ID?: string;
    FACEBOOK_APP_ID?: string;
    FACEBOOK_APP_SECRET?: string;
    JWT_SECRET?: string;
    ENCRYPTION_KEY?: string;
    SENTRY_DSN?: string;
    DATADOG_API_KEY?: string;
    CORS_ORIGIN: string;
    RUNLOOP_API_KEY?: string;
}
declare class EnvironmentLoader {
    private config;
    private loaded;
    constructor();
    private loadEnvironment;
    private findRootEnvFile;
    private parseEnvironment;
    getConfig(): EnvConfig;
    validateRequired(requiredVars: (keyof EnvConfig)[]): void;
    validateServiceConfig(serviceName: string, requiredVars: (keyof EnvConfig)[]): void;
    isConfigured(varName: keyof EnvConfig): boolean;
    getServicePort(serviceName: string): number;
    getServiceUrl(serviceName: string): string;
}
export declare const env: EnvironmentLoader;
export default env;
//# sourceMappingURL=index.d.ts.map