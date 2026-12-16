export default async function run(page, ui) {
  // Log in if needed
  if (page.url().includes("login")) {
    await page.evaluate(() => {
      localStorage.setItem("pasan_user", JSON.stringify({ name: "Admin", role: "Administrator", username: "admin" }));
    });
    await page.goto(page.url().replace("login.html", "customers.html"));
  }
  const errs = [];
  page.on("pageerror", e => errs.push("pageerror: " + e.message));
  page.on("console", m => { if (m.type() === "error") errs.push("console: " + m.text()); });
  await page.fill("#cName", "Test Customer QA");
  await page.fill("#cPhone", "09171234567");
  await page.fill("#cAddr", "Test Address");
  await page.click("#custForm button[type=submit]");
  await page.waitForTimeout(400);
  const stored = await page.evaluate(() => localStorage.getItem("pasan_customers"));
  const grid = await page.evaluate(() => document.getElementById("custGrid").innerText.slice(0, 300));
  return { errs, stored, grid };
}
