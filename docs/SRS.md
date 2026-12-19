# Fizoo — Clothing Shopping App SRS (Final Draft)
Date: 2026-12-19 | Status: Muhammad ki approval baqi

## 1. Introduction
Fizoo aik asal clothing business ki shopping app hai (dummy nahi). Mard aur aurten
dono customers, delivery poora Pakistan. Design video jaisa premium: cream background,
rail par latki products, swipe carousel, serif headings. Brand logo: Maroon Gold
(mehroon background, sunehra "Fizoo"). Language: English only. Play Store nahi,
sirf APK share hoga.

Design notes (dusri video @hammadsami__ "Mocha Relic" website se, 2026-12-19):
rail par center product bara aur saaf, side wale faded; neeche chalti hui
marquee strip (offer/newsletter text); About/Contact corners me; size select
hone par Add button ka rang badle; checkout side se slide hone wala panel
(app me bottom sheet ki shakal me).

Design notes (teesri video @hammadsami__ "UNKNOWN" website, pant/dusri chezon ke liye):
categories alag sections me (Tops, Pants waghera) har section ke sath "View All";
product ki model wali photo + sirf kapray wali photo dono; WhatsApp chat button
(customer seedha WhatsApp par sawal pooch sake); newsletter/email signup
("exclusive deals"); footer me dukaan ka address, timings, links.

## 2. Technology
- Flutter (Android), state management: Riverpod (Muhammad ka faisla)
- Backend: Firebase free tier (Auth, Firestore, Storage) — login, products,
  orders, admin sab online taake har phone par same data aye
- Clean code: feature-first folders (auth, home, products, cart, orders, admin,
  profile), har feature me models / repository / providers / screens / widgets alag;
  theme/colors aik jaga; Firebase sirf repository layer me

## 3. User Roles
- Customer: signup/login, shopping, orders, reviews
- Admin (Muhammad ya aur log, multi-admin): products, orders, settings, coupons

## 4. Customer Features
1. Splash + onboarding (short)
2. Signup/Login (email + password), forgot password, profile edit, saved addresses
3. Home: brand, search/wishlist/bag icons, tabs, rail swipe carousel,
   categories, featured/sale section
4. Shop: product grid, category filter (Men/Women/Hoodies/T-Shirts/Jackets/
   Trousers/Kurti waghera), sort by price, search by name
5. Product Detail: photos, color dots, size S/M/L/XL, price + sale price,
   stock status, description, ratings/reviews, Add to bag, wishlist heart
6. Wishlist: save/remove, move to bag
7. Bag/Cart: quantity +/-, remove, coupon code, subtotal, delivery, total
8. Checkout: naam, mobile, address, sheher; payment choose:
   - Cash on Delivery
   - JazzCash manual (number show, screenshot/reference upload)
   - Bank transfer manual (account show, screenshot/reference)
   - Merchant online payment (structure ready, keys baad me)
9. Orders: order placed confirmation + number, My Orders, order detail,
   status steps Pending → Confirmed → Shipped → Delivered / Cancelled
10. Notifications: order status change par khabar
11. Reviews: delivered product par star rating + comment
12. Return/Exchange policy screen, About/Contact screen
13. Dark mode toggle

## 5. Admin Panel Features
1. Admin login (role check), dashboard (aaj ke orders, total sale, pending orders)
2. Products: add/edit/delete, photos upload, price/sale price, colors, sizes, stock
3. Categories: add/edit/delete
4. Orders: list, detail, status change, payment screenshot verify, cancel
5. Coupons: code, discount %, expiry, active/inactive
6. Settings: delivery charges, free delivery threshold, JazzCash number,
   bank account details, shop contact
7. Users/Admins: admin banana/hatana
8. Reviews: dekhna, inappropriate delete karna

## 6. Data (Firestore)
users, products, categories, orders, coupons, reviews, settings, notifications

## 7. Performance (Muhammad ki requirement, 2026-12-19)
- App fast aur smooth chale, high quality performance: images cached aur
  compressed, lists lazy load (pagination), const widgets, Riverpod se sirf
  zaroori hissa rebuild ho, carousel animation 60fps smooth, app size chhota
  (release build, split/shrink), slow internet par bhi loading indicators aur
  cached data se app atke nahi

## 8. Testing
- Unit tests: cart total, delivery, coupon discount, models
- Widget tests: main screens
- Manual QA poora flow: signup → browse → cart → checkout (COD + manual payment)
  → order → admin status change → notification; galat password, khaali cart,
  out-of-stock cases
- Delivery se pehle agent check; Muhammad ka phone final judge

## 9. Delivery
- Release APK (GitHub release link), sample products pehle se dalay hue,
  admin se sab change ho sakega
- Merchant payment ki asal keys Muhammad dega jab account khule; tab tak manual chalega
