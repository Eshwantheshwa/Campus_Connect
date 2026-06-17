import { Builder, By, until } from 'selenium-webdriver';
import chrome from 'selenium-webdriver/chrome.js';
import assert from 'assert';

describe('Campus Connect Login E2E Tests', function () {
  // Extend timeout for E2E browser startup and navigation
  this.timeout(30000);
  
  let driver;
  const targetUrl = process.env.TEST_URL || 'http://localhost:5173/Campus_Connect/#/login';

  before(async function () {
    const options = new chrome.Options();
    
    // Crucial flags for running Chrome in headless CI environments (GitHub Actions)
    if (process.env.CI || process.env.HEADLESS === 'true') {
      options.addArguments('--headless=new');
      options.addArguments('--no-sandbox');
      options.addArguments('--disable-gpu');
      options.addArguments('--disable-dev-shm-usage');
    }

    driver = await new Builder()
      .forBrowser('chrome')
      .setChromeOptions(options)
      .build();
  });

  after(async function () {
    if (driver) {
      await driver.quit();
    }
  });

  it('should successfully log in with valid credentials and redirect to dashboard', async function () {
    console.log(`Navigating to: ${targetUrl}`);
    await driver.get(targetUrl);

    // Wait for the login form to load (specifically checking for the email input field)
    const emailField = await driver.wait(
      until.elementLocated(By.id('email')),
      10000,
      'Email input field not found on page'
    );

    const passwordField = await driver.findElement(By.id('password'));
    const loginButton = await driver.findElement(By.id('login-button'));

    // Input credentials
    await emailField.clear();
    await emailField.sendKeys('admin@campusconnect.com');
    
    await passwordField.clear();
    await passwordField.sendKeys('password123');

    // Click Login
    console.log('Clicking the sign in button...');
    await loginButton.click();

    // Wait for authentication and redirect by looking for dashboard elements
    const dashboardView = await driver.wait(
      until.elementLocated(By.id('dashboard-view')),
      10000,
      'Dashboard view did not load after clicking login'
    );

    // Assert that the dashboard view is displayed
    const isDisplayed = await dashboardView.isDisplayed();
    assert.strictEqual(isDisplayed, true, 'Dashboard view is not visible');

    // Assert that the URL contains the dashboard hash route
    const currentUrl = await driver.getCurrentUrl();
    console.log(`Successfully redirected to: ${currentUrl}`);
    assert.ok(
      currentUrl.includes('#/dashboard'),
      `Expected URL to contain '#/dashboard', but got '${currentUrl}'`
    );
  });

  it('should display error message on invalid credentials', async function () {
    await driver.get(targetUrl);

    const emailField = await driver.wait(
      until.elementLocated(By.id('email')),
      10000
    );
    const passwordField = await driver.findElement(By.id('password'));
    const loginButton = await driver.findElement(By.id('login-button'));

    // Input wrong credentials
    await emailField.clear();
    await emailField.sendKeys('wrong@campusconnect.com');
    await passwordField.clear();
    await passwordField.sendKeys('wrongpassword');

    // Click Login
    await loginButton.click();

    // Wait for error message container
    const errorMessage = await driver.wait(
      until.elementLocated(By.id('error-message')),
      5000,
      'Error message element did not appear'
    );

    const text = await errorMessage.getText();
    assert.strictEqual(text, 'Invalid email or password');
  });
});
