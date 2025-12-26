const express = require('express');
const path = require('path');
require('dotenv').config();
const app = express();
const cors = require('cors');
// allow CORS for local frontend during development
app.use(cors({ origin: true, credentials: true }));
// increase JSON body size limit to allow storing base64 images in request bodies
app.use(express.json({ limit: '16mb' }));
// also accept urlencoded bodies with the same limit
app.use(express.urlencoded({ extended: true, limit: '16mb' }));
// 静态文件服务
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));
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
const uploadRoute = require('./routes/upload');
app.use('/api/upload', uploadRoute);
// merchant routes (merchant role)
const merchantRoute = require('./routes/merchant');
app.use('/api/merchant', merchantRoute);
 

const os = require('os');

const PORT = process.env.PORT || 3000;
// Allow overriding bind host via env var, default to 0.0.0.0 (all interfaces)
const HOST = process.env.HOST || '0.0.0.0';

app.listen(PORT, HOST, () => {
	console.log(`Server started on ${HOST}:${PORT}`);

	// print candidate LAN IPv4 addresses to make it easy to connect from other devices
	const nets = os.networkInterfaces();
	const addresses = [];
	for (const name of Object.keys(nets)) {
		for (const net of nets[name]) {
			// Skip over non-ipv4 and internal (i.e. 127.0.0.1) addresses
			if (net.family === 'IPv4' && !net.internal) {
				addresses.push(net.address);
			}
		}
	}

	if (addresses.length) {
		console.log('Accessible on your LAN at:');
		addresses.forEach((addr) => console.log(`  http://${addr}:${PORT}/`));
	} else {
		console.log('No non-internal IPv4 addresses found. Use localhost or check network.');
	}
});
