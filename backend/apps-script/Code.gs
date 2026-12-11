/**
 * iSTORE Google Apps Script API
 * Deploy as Web App: Execute as Me; access Anyone.
 * Run setupStore() once from the Apps Script editor before deploying.
 */
const STORE_SHEETS = {
  Products: ['id','sku','name','category','detail','image','gallery','videoUrl','price','old','stock','description','highlights','specifications','warranty','status','updatedAt'],
  Orders: ['id','customer','phone','address','itemsJson','total','payment','status','createdAt'],
  Reviews: ['id','sku','name','rating','body','status','createdAt'],
  Site: ['key','valueJson','status','updatedAt'],
  Media: ['id','name','mimeType','url','driveFileId','createdAt']
};

function setupStore() {
  const props = PropertiesService.getScriptProperties();
  let spreadsheetId = props.getProperty('STORE_SPREADSHEET_ID');
  let ss;
  if (spreadsheetId) {
    ss = SpreadsheetApp.openById(spreadsheetId);
  } else {
    ss = SpreadsheetApp.create('iSTORE - Cơ sở dữ liệu cửa hàng');
    spreadsheetId = ss.getId();
    props.setProperty('STORE_SPREADSHEET_ID', spreadsheetId);
  }
  Object.keys(STORE_SHEETS).forEach(name => {
    let sh = ss.getSheetByName(name);
    if (!sh) sh = ss.insertSheet(name);
    if (sh.getLastRow() === 0) sh.appendRow(STORE_SHEETS[name]);
  });
  const first = ss.getSheets()[0];
  if (first.getName() === 'Sheet1' && first.getLastRow() === 0) ss.deleteSheet(first);
  let folderId = props.getProperty('STORE_MEDIA_FOLDER_ID');
  if (!folderId) {
    const folder = DriveApp.createFolder('iSTORE Media');
    folderId = folder.getId();
    props.setProperty('STORE_MEDIA_FOLDER_ID', folderId);
  }
  let password = props.getProperty('ADMIN_PASSWORD');
  if (!password) {
    password = Utilities.getUuid().replace(/-/g, '') + Utilities.getUuid().slice(0, 8);
    props.setProperty('ADMIN_PASSWORD', password);
    Logger.log('ONE-TIME iSTORE ADMIN PASSWORD: ' + password);
  }
  Logger.log('STORE_SPREADSHEET_ID: ' + spreadsheetId);
  Logger.log('SPREADSHEET_URL: ' + ss.getUrl());
  Logger.log('MEDIA_FOLDER_ID: ' + folderId);
  Logger.log('Copy the one-time admin password from this execution log. Store it securely.');
  return { spreadsheetUrl: ss.getUrl(), mediaFolderId: folderId };
}

function doGet(e) {
  const p = (e && e.parameter) || {};
  const action = String(p.action || 'health');
  let result;
  try {
    if (action === 'health') result = { ok: true, service: 'iSTORE API', version: '1.0.0' };
    else if (action === 'bootstrap') result = publicBootstrap_();
    else if (action === 'products') result = { ok: true, products: readRows_('Products').filter(x => x.status !== 'Ẩn') };
    else if (action === 'product') result = { ok: true, product: readRows_('Products').find(x => String(x.sku) === String(p.sku)) || null };
    else if (action === 'reviews') result = { ok: true, reviews: readRows_('Reviews').filter(x => String(x.sku) === String(p.sku) && x.status === 'approved') };
    else if (action === 'site') result = { ok: true, site: readSite_('published') };
    else throw new Error('Unknown action');
  } catch (err) { result = { ok: false, error: String(err.message || err) }; }
  return jsonp_(result, p.callback);
}

function doPost(e) {
  let payload = {};
  try {
    payload = JSON.parse((e && e.parameter && e.parameter.payload) || '{}');
    const result = routePost_(payload);
    return postMessage_(result, payload.requestId);
  } catch (err) {
    return postMessage_({ ok: false, error: String(err.message || err) }, payload.requestId);
  }
}

function routePost_(p) {
  const action = String(p.action || '');
  if (action === 'login') {
    const expected = PropertiesService.getScriptProperties().getProperty('ADMIN_PASSWORD');
    if (!expected || !constantTimeEquals_(String(p.password || ''), expected)) throw new Error('Mật khẩu quản trị không đúng.');
    const token = Utilities.getUuid() + Utilities.getUuid();
    CacheService.getScriptCache().put('admin:' + token, '1', 21600);
    return { ok: true, token: token, expiresIn: 21600 };
  }
  if (action === 'submitReview') {
    const review = p.review || {};
    const sku = String(review.sku || '').trim();
    if (!sku || !readRows_('Products').some(x => String(x.sku) === sku)) throw new Error('Sản phẩm không tồn tại.');
    const rating = Math.max(1, Math.min(5, Number(review.rating) || 0));
    const name = String(review.name || '').trim().slice(0, 80);
    const body = String(review.body || '').trim().slice(0, 1500);
    if (!name || !body || !rating) throw new Error('Vui lòng nhập tên, điểm và nội dung đánh giá.');
    appendObject_('Reviews', { id: Utilities.getUuid(), sku, name, rating, body, status: 'pending', createdAt: new Date().toISOString() });
    return { ok: true, message: 'Đánh giá đã gửi và đang chờ duyệt.' };
  }
  if (action === 'createOrder') {
    const order = p.order || {};
    const customer = String(order.customer || '').trim();
    const phone = String(order.phone || '').trim();
    const address = String(order.address || '').trim();
    const items = Array.isArray(order.items) ? order.items : [];
    if (!customer || !phone || !address || !items.length) throw new Error('Thiếu thông tin nhận hàng hoặc sản phẩm.');
    const lock = LockService.getScriptLock(); lock.waitLock(20000);
    try {
      const products = readRows_('Products');
      let total = 0, normalized = [];
      items.forEach(item => {
        const product = products.find(x => String(x.sku) === String(item.sku));
        const qty = Math.max(1, Math.floor(Number(item.qty) || 1));
        if (!product) throw new Error('Không tìm thấy sản phẩm ' + item.sku);
        if (Number(product.stock) < qty) throw new Error('Không đủ tồn kho: ' + product.name);
        total += Number(product.price) * qty;
        normalized.push({ sku: product.sku, name: product.name, price: Number(product.price), qty: qty });
      });
      normalized.forEach(item => {
        const row = findRow_('Products', 'sku', item.sku);
        updateCell_('Products', row, 'stock', Number(products.find(x => String(x.sku) === String(item.sku)).stock) - item.qty);
      });
      const id = 'IS-' + Utilities.formatDate(new Date(), Session.getScriptTimeZone(), 'yyyyMMdd-HHmmss') + '-' + Math.floor(Math.random() * 900 + 100);
      appendObject_('Orders', { id, customer, phone, address, itemsJson: JSON.stringify(normalized), total, payment: 'COD', status: 'Chờ xác nhận', createdAt: new Date().toISOString() });
      return { ok: true, orderId: id, total: total };
    } finally { lock.releaseLock(); }
  }
  requireAdmin_(p.token);
  if (action === 'adminBootstrap') return { ok: true, products: readRows_('Products'), orders: readRows_('Orders'), reviews: readRows_('Reviews'), siteDraft: readSite_('draft'), sitePublished: readSite_('published') };
  if (action === 'saveProduct') {
    const item = normalizeProduct_(p.product || {});
    if (!item.sku || !item.name) throw new Error('Tên và SKU là bắt buộc.');
    const existing = readRows_('Products').find(x => String(x.sku) === String(item.sku));
    const row = existing ? findRow_('Products', 'sku', item.sku) : 0;
    item.updatedAt = new Date().toISOString();
    if (row) { item.id = existing.id; writeObject_('Products', row, item); } else { item.id = Utilities.getUuid(); appendObject_('Products', item); }
    return { ok: true, product: item, products: readRows_('Products') };
  }
  if (action === 'deleteProduct') {
    const row = findRow_('Products', 'sku', p.sku);
    if (!row) throw new Error('Không tìm thấy sản phẩm.');
    sheet_('Products').deleteRow(row);
    return { ok: true };
  }
  if (action === 'updateOrder') {
    const row = findRow_('Orders', 'id', p.id);
    if (!row) throw new Error('Không tìm thấy đơn hàng.');
    updateCell_('Orders', row, 'status', String(p.status || 'Chờ xác nhận'));
    return { ok: true };
  }
  if (action === 'moderateReview') {
    const row = findRow_('Reviews', 'id', p.id);
    if (!row) throw new Error('Không tìm thấy đánh giá.');
    if (p.remove) sheet_('Reviews').deleteRow(row);
    else updateCell_('Reviews', row, 'status', p.status === 'approved' ? 'approved' : 'pending');
    return { ok: true, reviews: readRows_('Reviews') };
  }
  if (action === 'saveSiteDraft') {
    writeSite_('draft', p.site || {});
    return { ok: true };
  }
  if (action === 'publishSite') {
    writeSite_('published', p.site || {});
    return { ok: true };
  }
  if (action === 'uploadMedia') {
    const file = p.file || {};
    const data = String(file.data || '');
    const match = data.match(/^data:([^;]+);base64,([\s\S]+)$/);
    if (!match) throw new Error('Dữ liệu ảnh không hợp lệ.');
    const bytes = Utilities.base64Decode(match[2]);
    if (bytes.length > 8 * 1024 * 1024) throw new Error('Ảnh vượt quá 8 MB.');
    const blob = Utilities.newBlob(bytes, match[1], String(file.name || 'upload'));
    const folder = DriveApp.getFolderById(PropertiesService.getScriptProperties().getProperty('STORE_MEDIA_FOLDER_ID'));
    const saved = folder.createFile(blob);
    saved.setSharing(DriveApp.Access.ANYONE_WITH_LINK, DriveApp.Permission.VIEW);
    const url = 'https://drive.google.com/uc?export=view&id=' + saved.getId();
    appendObject_('Media', { id: Utilities.getUuid(), name: saved.getName(), mimeType: match[1], url, driveFileId: saved.getId(), createdAt: new Date().toISOString() });
    return { ok: true, url: url };
  }
  throw new Error('Unknown action');
}

function publicBootstrap_() {
  return { ok: true, products: readRows_('Products').filter(x => x.status !== 'Ẩn'), site: readSite_('published') };
}
function normalizeProduct_(p) {
  const out = Object.assign({}, p);
  ['gallery','highlights'].forEach(k => { if (typeof out[k] === 'string') out[k] = out[k].split(/\r?\n/).map(x => x.trim()).filter(Boolean); if (!Array.isArray(out[k])) out[k] = []; });
  if (typeof out.specifications === 'string') out.specifications = Object.fromEntries(out.specifications.split(/\r?\n/).map(x => x.split(':')).filter(x => x.length > 1).map(x => [x.shift().trim(), x.join(':').trim()]));
  out.specifications = out.specifications && typeof out.specifications === 'object' ? out.specifications : {};
  ['price','old','stock'].forEach(k => out[k] = Math.max(0, Number(out[k]) || 0));
  out.status = out.stock === 0 ? 'Hết hàng' : out.stock < 5 ? 'Sắp hết' : (out.status || 'Đang bán');
  return out;
}
function readSite_(status) {
  const rows = readRows_('Site');
  const row = rows.find(x => x.status === status && x.key === 'site');
  return row ? JSON.parse(row.valueJson || '{}') : {};
}
function writeSite_(status, site) {
  const sh = sheet_('Site'), rows = readRows_('Site');
  const row = rows.find(x => x.status === status && x.key === 'site');
  const valueJson = JSON.stringify(site);
  if (row) writeObject_('Site', findRow_('Site', 'status', status), { key: 'site', valueJson, status, updatedAt: new Date().toISOString() });
  else appendObject_('Site', { key: 'site', valueJson, status, updatedAt: new Date().toISOString() });
}
function requireAdmin_(token) {
  if (!token || CacheService.getScriptCache().get('admin:' + token) !== '1') throw new Error('Phiên quản trị hết hạn. Đăng nhập lại.');
}
function constantTimeEquals_(a, b) {
  if (a.length !== b.length) return false;
  let n = 0; for (let i = 0; i < a.length; i++) n |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return n === 0;
}
function ss_() {
  const id = PropertiesService.getScriptProperties().getProperty('STORE_SPREADSHEET_ID');
  if (!id) throw new Error('Chưa chạy setupStore().');
  return SpreadsheetApp.openById(id);
}
function sheet_(name) {
  const sh = ss_().getSheetByName(name);
  if (!sh) throw new Error('Thiếu bảng ' + name + '. Hãy chạy setupStore().');
  return sh;
}
function readRows_(name) {
  const sh = sheet_(name), values = sh.getDataRange().getValues();
  if (values.length < 2) return [];
  const headers = values[0].map(String);
  return values.slice(1).filter(r => r.some(v => v !== '')).map(r => {
    const o = {}; headers.forEach((h, i) => o[h] = r[i]);
    ['gallery','highlights','specifications','itemsJson'].forEach(k => { if (typeof o[k] === 'string' && (o[k].startsWith('[') || o[k].startsWith('{'))) { try { o[k] = JSON.parse(o[k]); } catch (_) {} } });
    return o;
  });
}
function appendObject_(name, obj) {
  const sh = sheet_(name), headers = STORE_SHEETS[name];
  sh.appendRow(headers.map(h => serialize_(obj[h])));
}
function writeObject_(name, row, obj) {
  const sh = sheet_(name), headers = STORE_SHEETS[name];
  sh.getRange(row, 1, 1, headers.length).setValues([headers.map(h => serialize_(obj[h]))]);
}
function serialize_(v) {
  if (v === undefined || v === null) return '';
  return typeof v === 'object' ? JSON.stringify(v) : v;
}
function findRow_(name, key, value) {
  const sh = sheet_(name), headers = STORE_SHEETS[name], col = headers.indexOf(key) + 1;
  if (col < 1 || sh.getLastRow() < 2) return 0;
  const found = sh.getRange(2, col, sh.getLastRow() - 1, 1).createTextFinder(String(value)).matchEntireCell(true).findNext();
  return found ? found.getRow() : 0;
}
function updateCell_(name, row, key, value) {
  const col = STORE_SHEETS[name].indexOf(key) + 1;
  if (!row || col < 1) throw new Error('Không tìm thấy dòng/cột.');
  sheet_(name).getRange(row, col).setValue(serialize_(value));
}
function jsonp_(data, callback) {
  const json = JSON.stringify(data).replace(/</g, '\\u003c');
  if (callback && /^[A-Za-z_$][\w$]*$/.test(callback)) return ContentService.createTextOutput(callback + '(' + json + ');').setMimeType(ContentService.MimeType.JAVASCRIPT);
  return ContentService.createTextOutput(json).setMimeType(ContentService.MimeType.JSON);
}
function postMessage_(data, requestId) {
  const message = JSON.stringify({ requestId: requestId || '', data: data }).replace(/</g, '\\u003c');
  return HtmlService.createHtmlOutput('<!doctype html><html><body><script>parent.postMessage(' + message + ', "*");</script>OK</body></html>').setXFrameOptionsMode(HtmlService.XFrameOptionsMode.ALLOWALL);
}
