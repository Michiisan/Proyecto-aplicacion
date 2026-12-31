import { chromium } from 'playwright';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const BASE_URL = 'https://ecommerce-junior.vercel.app';
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const OUTPUT_DIR = path.join(__dirname, '../docs/screenshots');

async function captureScreenshots() {
  if (!fs.existsSync(OUTPUT_DIR)) {
    fs.mkdirSync(OUTPUT_DIR, { recursive: true });
  }

  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });

  const pages = [
    { path: '/', name: 'homepage' },
    { path: '/dashboard', name: 'dashboard' },
    { path: '/admin/products', name: 'admin-products' },
    { path: '/admin/orders', name: 'admin-orders' },
    { path: '/checkout', name: 'checkout' },
  ];

  for (const { path: urlPath, name } of pages) {
    try {
      console.log(`Capturing ${name}...`);
      await page.goto(`${BASE_URL}${urlPath}`, { waitUntil: 'domcontentloaded', timeout: 30000 });
      await page.waitForTimeout(1000);
      await page.screenshot({ path: path.join(OUTPUT_DIR, `${name}.png`), fullPage: true });
      console.log(`✓ Saved ${name}.png`);
    } catch (error) {
      console.error(`✗ Failed to capture ${name}:`, error);
    }
  }

  const mobilePage = await browser.newPage({ viewport: { width: 390, height: 844 } });
  for (const { path: urlPath, name } of pages.slice(0, 2)) {
    try {
      console.log(`Capturing mobile ${name}...`);
      await mobilePage.goto(`${BASE_URL}${urlPath}`, { waitUntil: 'domcontentloaded', timeout: 30000 });
      await mobilePage.waitForTimeout(1000);
      await mobilePage.screenshot({ path: path.join(OUTPUT_DIR, `${name}-mobile.png`), fullPage: true });
      console.log(`✓ Saved ${name}-mobile.png`);
    } catch (error) {
      console.error(`✗ Failed to capture mobile ${name}:`, error);
    }
  }

  await browser.close();
  console.log('\n✅ All screenshots captured to docs/screenshots/');
}

captureScreenshots().catch(console.error);