# Sell and promote SituationalAware in the Connect IQ Store

Use the **Connect IQ Store** to sell the watch face. Garmin handles the purchase through its merchant program. Customers pay for the watch face through the store. You do not need to write a checkout screen or collect a fee each time someone installs it.

For visibility inside Garmin’s apps, start with a strong store listing and request editorial placement. I found no public self-service program for buying ads in the Garmin Connect activity feed. The [Connect IQ developer marketing form](https://www.garmin.com/en-US/forms/ciq-dev-marketing-request/) is a way to request consideration. It does not guarantee placement.

Checked December 12, 2026. Recheck Garmin’s fees, eligibility and submission requirements before enrolling.

## 1. Decide whether to enroll

Garmin lists both current targets as eligible for paid apps. Check [merchant eligibility](https://developer.garmin.com/connect-iq/monetization/merchant-onboarding/) for your business location and [sales availability](https://developer.garmin.com/connect-iq/monetization/app-sales/) for the countries and devices you plan to reach.

| Item | What to budget for |
| --- | --- |
| Merchant enrollment | US$100 each year, nonrefundable |
| Garmin’s share | 15% of the price before sales tax |
| Developer’s share | 85% before applicable digital service taxes, currency conversion and refunds |
| Payouts | Monthly, with a US$10 minimum balance and a 48-hour customer return window |

**Example budget.** At a hypothetical US$3.00 price before tax, each completed sale yields US$2.55 before other deductions. It takes 40 such sales to cover the annual fee alone. Choose an actual tier from [Garmin’s price points](https://developer.garmin.com/connect-iq/monetization/price-points/) in the dashboard. Local prices vary.

If you plan to charge from launch, test privately first. [Garmin’s sales rules](https://developer.garmin.com/connect-iq/monetization/app-sales/) explain that converting a published free app to paid triggers another review, temporarily removes the listing and requires existing users to purchase it to continue.

## 2. Set up the merchant account

1. Sign in with the Garmin account that will own the listing. Open the [Connect IQ developer dashboard](https://apps.garmin.com/en-US/developer/dashboard).
2. Open **Merchant Account → Set Up Merchant Account**. Select the individual or organization option that matches your business.
3. Follow Garmin’s prompts for identity, address, tax and payout details. Enter sensitive information only in the enrollment portal.
4. Review the agreement and annual fee before paying. Allow several days for verification and watch for follow-up requests. Wait for approval before submitting the paid listing.

See [Garmin’s onboarding guide](https://developer.garmin.com/connect-iq/monetization/merchant-onboarding/) for the documents required in your region.

## 3. Prepare the release

- [ ] Keep the existing application ID in [manifest.xml](../WatchFace/manifest.xml) and securely back up the original signing key outside the repository. Use that same identity for updates.
- [ ] Verify the current targets, **fēnix 8 AMOLED 47 mm** (`fenix847mm`) and **fēnix 8 Solar 51 mm** (`fenix8solar51mm`). The manifest requires Connect IQ API 6.0.3. Check the store’s generated compatibility list before advertising other models.
- [ ] Follow [DEPLOYMENT.md](DEPLOYMENT.md) for private testing. Check both screen types, long presses, battery use, readability in low power mode, missing sensor samples and unavailable location. Test on physical watches where possible.
- [ ] Check the launcher icon at each target size. Verify that every setting exposed to customers works or remove unused settings before release.
- [ ] Publish a privacy notice and support contact. Explain how the face uses location for coordinates and solar/lunar calculations, and sensor history for elevation, heart rate and Body Battery. Describe actual data handling and retention. The current manifest requests Positioning and SensorHistory, with no Communications permission.
- [ ] Review [Garmin’s app review guidelines](https://developer.garmin.com/connect-iq/articles/app-review-guidelines/Overview.html). Use artwork you own or have permission to distribute. Avoid medical claims or promises of continuous GPS tracking.

## 4. Export and submit the paid watch face

1. Open the `WatchFace` folder containing `monkey.jungle` in VS Code. Confirm **Monkey C: Developer Key Path** points to your original signing key.
2. Press **Ctrl+Shift+P** and run **Monkey C: Export Project**. Check the supported products and languages, choose an output folder and finish the wizard.
3. Locate the exported **`.iq` package**. It contains the builds for the supported products. Keep the individual `.prg` files for USB testing.
4. In the dashboard, choose **Upload an App** or follow [Garmin’s submission page](https://developer.garmin.com/connect-iq/submit-an-app/). Upload the `.iq` file.
5. When asked about monetization, select **Yes, through Garmin CIQ merchant account** and choose a price tier. If the option is missing, verify merchant approval and the account you signed in with before continuing.
6. After package validation, complete the watch face listing. Add the description, images, version and release notes, support contact and privacy information. Check the displayed price and compatibility.
7. Preview the listing, submit for review and use the developer preview to test installation while approval is pending. After approval, open the public listing on a paired phone and verify the price, images and device support. Save the public listing URL.

For future releases, export a fresh `.iq` package and update the existing listing. Include release notes and verify that the price remains correct.

## 5. Build a listing that shows why the face is useful

**Suggested title** — SituationalAware

**Suggested tagline** — Daylight, elevation and health at a glance.

**Draft description**

> Check how much daylight is left and see how your elevation has changed over the last three hours. Hold the time to cycle through dawn and dusk, sunrise and sunset, and the clock. Hold altitude to see the elevation graph, then hold anywhere on the graph to return. Hold the date to check steps, heart rate and Body Battery. Hold the date again to return.
>
> Altitude is shown in feet. Solar and lunar event times depend on an available location. The graph uses the elevation history available on your watch, so it may show less than three hours after a restart. Missing readings appear as dashes.

**Image plan**

| Placement | What to show |
| --- | --- |
| Hero image | A readable main face, the product name and the short tagline |
| First screenshot | Main face with altitude and lunar details, using simulated coordinates to protect your location |
| Second screenshot | Three-hour elevation graph with a visible climb and descent |
| Third screenshot | Health view with all three measurements visible |
| Fourth screenshot | Dawn and dusk or sunrise and sunset |

Use real captures from the release build. Follow the uploader’s current image dimensions and preview the result at phone size. Check [Garmin’s brand guidelines](https://developer.garmin.com/brand-guidelines/connect-iq/) before adding any logos or badges.

## 6. Request promotion and measure results

1. Once the listing is public, open the [Connect IQ Developer Marketing Request Form](https://www.garmin.com/en-US/forms/ciq-dev-marketing-request/). Request a feature in the Connect IQ Store. Include the public listing URL, a concise pitch, the launch date and links to the hero image and screenshots where the form permits.
2. Prepare localized listing copy and matching hero images for languages you support. Garmin’s [editorial guidance](https://forums.garmin.com/developer/connect-iq/b/news-announcements/posts/we-want-you-to-feel-seen) explains the role of the hero image in featured placements.
3. Share the store URL on your own website and social channels. A short demo can show all three gestures in sequence. If you buy advertising elsewhere, link directly to the store and track spending separately.
4. Review purchases, refunds, payouts and support questions after the first month. Compare net proceeds with the annual fee and any advertising costs before increasing spending.

**Sample feature request**

> Please consider SituationalAware for an outdoor watch face feature in the Connect IQ Store. Hikers can check sunset, review a three-hour elevation graph and see their health readings with three long-press gestures. The attached images show the main face, elevation graph and health view.
>
> Store listing — [insert public URL]
> Launch date — [insert date]
> Media and contact — [insert link and support email]

Replace the placeholders and attach or link the images before sending.
