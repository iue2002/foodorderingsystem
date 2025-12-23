const express = require('express');
require('dotenv').config();
const app = express();
app.use(express.json());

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

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Server started on ${PORT}`));
