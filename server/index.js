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

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Server started on ${PORT}`));
