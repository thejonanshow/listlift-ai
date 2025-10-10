import fs from 'fs';
import path from 'path';
import { API_LIMITS, getSafeLimit, getEmergencyLimit } from './usage-limits.js';

interface UsageData {
  google_vision: number;
  anthropic: number;
  cloudinary: number;
  azure_vision: number;
  gemini: number;
  groq: number;
  last_reset: string;
  current_month: string;
}

const USAGE_FILE = path.join(process.cwd(), 'api-usage.json');

class UsageTracker {
  private usage: UsageData;

  constructor() {
    this.usage = this.loadUsage();
    this.checkAndResetIfNeeded();
  }

  private loadUsage(): UsageData {
    try {
      if (fs.existsSync(USAGE_FILE)) {
        const data = fs.readFileSync(USAGE_FILE, 'utf8');
        return JSON.parse(data);
      }
    } catch (error) {
      console.error('Failed to load usage data:', error);
    }

    // Return default usage data
    return this.getDefaultUsage();
  }

  private getDefaultUsage(): UsageData {
    const now = new Date();
    return {
      google_vision: 0,
      anthropic: 0,
      cloudinary: 0,
      azure_vision: 0,
      gemini: 0,
      groq: 0,
      last_reset: now.toISOString(),
      current_month: `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`
    };
  }

  private saveUsage(): void {
    try {
      fs.writeFileSync(USAGE_FILE, JSON.stringify(this.usage, null, 2));
    } catch (error) {
      console.error('❌ CRITICAL: Failed to save usage data:', error);
    }
  }

  private checkAndResetIfNeeded(): void {
    const now = new Date();
    const currentMonth = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;

    if (this.usage.current_month !== currentMonth) {
      console.log('🔄 Resetting API usage counters for new month:', currentMonth);
      this.usage = this.getDefaultUsage();
      this.usage.current_month = currentMonth;
      this.saveUsage();
    }
  }

  /**
   * Check if we can make an API call without exceeding limits
   * @returns { allowed: boolean, reason?: string }
   */
  canUseService(service: keyof typeof API_LIMITS): { allowed: boolean; reason?: string; usage?: { current: number; limit: number; percentage: number } } {
    this.checkAndResetIfNeeded();

    const currentUsage = this.usage[service as keyof UsageData] as number;
    const safeLimit = getSafeLimit(service);
    const emergencyLimit = getEmergencyLimit(service);
    const actualLimit = API_LIMITS[service].free_tier_limit;

    // Calculate usage percentage
    const percentage = actualLimit > 0 ? (currentUsage / actualLimit) * 100 : 0;

    // HARD STOP at emergency threshold (95%)
    if (currentUsage >= emergencyLimit) {
      return {
        allowed: false,
        reason: `🚨 EMERGENCY STOP: ${service} usage at ${currentUsage}/${actualLimit} (${percentage.toFixed(1)}%). FREE TIER LIMIT ALMOST REACHED!`,
        usage: { current: currentUsage, limit: actualLimit, percentage }
      };
    }

    // WARNING at safety threshold (90%)
    if (currentUsage >= safeLimit) {
      console.warn(`⚠️  WARNING: ${service} usage at ${currentUsage}/${actualLimit} (${percentage.toFixed(1)}%). Approaching free tier limit!`);
    }

    return {
      allowed: true,
      usage: { current: currentUsage, limit: actualLimit, percentage }
    };
  }

  /**
   * Record that an API call was made
   */
  recordUsage(service: keyof typeof API_LIMITS): void {
    this.checkAndResetIfNeeded();
    
    const usageKey = service as keyof UsageData;
    if (typeof this.usage[usageKey] === 'number') {
      (this.usage[usageKey] as number)++;
      this.saveUsage();

      const currentUsage = this.usage[usageKey] as number;
      const limit = API_LIMITS[service].free_tier_limit;
      const percentage = limit > 0 ? (currentUsage / limit) * 100 : 0;

      console.log(`📊 ${service}: ${currentUsage}/${limit} (${percentage.toFixed(1)}%)`);

      // Alert if getting close to limit
      if (percentage >= 80) {
        console.warn(`⚠️  ${service} usage at ${percentage.toFixed(1)}%!`);
      }
    }
  }

  /**
   * Get current usage statistics
   */
  getUsageStats(): any {
    this.checkAndResetIfNeeded();

    const stats: any = {
      current_month: this.usage.current_month,
      last_reset: this.usage.last_reset,
      services: {}
    };

    for (const [service, count] of Object.entries(this.usage)) {
      if (service === 'last_reset' || service === 'current_month') continue;

      const limit = API_LIMITS[service as keyof typeof API_LIMITS]?.free_tier_limit || 0;
      const percentage = limit > 0 ? (count as number / limit) * 100 : 0;
      const safeLimit = getSafeLimit(service as keyof typeof API_LIMITS);

      stats.services[service] = {
        current: count,
        limit: limit,
        safe_limit: safeLimit,
        percentage: percentage.toFixed(2),
        status: percentage >= 95 ? '🚨 CRITICAL' : percentage >= 90 ? '⚠️  WARNING' : percentage >= 80 ? '⚡ CAUTION' : '✅ OK'
      };
    }

    return stats;
  }

  /**
   * Reset usage for a specific service (admin function)
   */
  resetService(service: keyof typeof API_LIMITS): void {
    const usageKey = service as keyof UsageData;
    if (typeof this.usage[usageKey] === 'number') {
      (this.usage[usageKey] as number) = 0;
      this.saveUsage();
      console.log(`✅ Reset usage for ${service}`);
    }
  }

  /**
   * Reset all usage (admin function)
   */
  resetAll(): void {
    this.usage = this.getDefaultUsage();
    this.saveUsage();
    console.log('✅ Reset all usage counters');
  }
}

// Singleton instance
export const usageTracker = new UsageTracker();
