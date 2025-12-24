const express = require('express');
require('dotenv').config();
const app = express();
const cors = require('cors');
// allow CORS for local frontend during development
app.use(cors({ origin: true, credentials: true }));
// increase JSON body size limit to allow storing base64 images in request bodies
app.use(express.json({ limit: '16mb' }));
// also accept urlencoded bodies with the same limit
app.use(express.urlencoded({ extended: true, limit: '16mb' }));
// global error handlers for debugging
process.on('uncaughtException', (err) => {
	console.error('UNCAUGHT EXCEPTION', err && err.stack ? err.stack : err);
});
process.on('unhandledRejection', (reason) => {
	console.error('UNHANDLED REJECTION', reason && reason.stack ? reason.stack : reason);
});

const healthRoute = require('./routes/health');
app.use('/api/health', healthRoute);
const authRoute = require('./routes/auth');
app.use('/api/auth', authRoute);
const dishesRoute = require('./routes/dishes');
app.use('/api/dishes', dishesRoute);
const ordersRoute = require('./routes/orders');
app.use('/api/orders', ordersRoute);
const adminRoute = require('./routes/admin');
app.use('/api/admin', adminRoute);
const categoriesRoute = require('./routes/categories');
app.use('/api/categories', categoriesRoute);
const addressesRoute = require('./routes/addresses');
app.use('/api/addresses', addressesRoute);
const reviewsRoute = require('./routes/reviews');
app.use('/api/reviews', reviewsRoute);
const couponsRoute = require('./routes/coupons');
app.use('/api/coupons', couponsRoute);
// merchant routes (merchant role)
const merchantRoute = require('./routes/merchant');
app.use('/api/merchant', merchantRoute);
 

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Server started on ${PORT}`));
