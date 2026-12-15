// @license magnet:?xt=urn:btih:8e4f440f4c65981c5bf93c76d35135ba5064d8b7&dn=apache-2.0.txt Apache-2.0
// Adapted from caddy's file server browser (modules/caddyhttp/fileserver/browse.html).
// Caddy renders sorting/pagination on the server; here the same markup is
// rendered statically and the sort links, filter and list/grid switch run in
// the browser, so the page looks and behaves the same without a backend.
const filterEl = document.getElementById('filter');
const CARET_UP = 'M18 14l-6 -6l-6 6h12';
const CARET_DOWN = 'M6 10l6 6l6 -6h-12';

function isDirRow(row) {
	return row.querySelector('td.size') === null;
}

function rowName(row) {
	const el = row.querySelector('.name');
	return el ? el.textContent.trim().toLowerCase() : '';
}

function rowSize(row) {
	const el = row.querySelector('td.size');
	return el ? Number(el.dataset.size || 0) : -1;
}

function rowTime(row) {
	const el = row.querySelector('time');
	return el ? el.getAttribute('datetime') || '' : '';
}

function applyFilter() {
	if (!filterEl) return;
	const q = filterEl.value.trim().toLowerCase();
	document.querySelectorAll('tr.file').forEach(function (el) {
		if (!q) {
			el.style.display = '';
			return;
		}
		const nameEl = el.querySelector('.name, .go-up');
		const nameVal = nameEl ? nameEl.textContent.trim().toLowerCase() : '';
		el.style.display = nameVal.indexOf(q) !== -1 ? '' : 'none';
	});
}

function sortRows(sort, order) {
	const tbody = document.querySelector('tbody');
	if (!tbody) return;
	const up = tbody.querySelector('tr.file .go-up');
	const upRow = up ? up.closest('tr') : null;
	const rows = Array.prototype.slice
		.call(tbody.querySelectorAll('tr.file'))
		.filter(function (r) { return r !== upRow; });
	const sign = order === 'desc' ? -1 : 1;

	rows.sort(function (a, b) {
		const ad = isDirRow(a), bd = isDirRow(b);
		if (sort !== 'name' && ad !== bd) return ad ? -1 : 1;
		let r;
		if (sort === 'size') {
			r = rowSize(a) - rowSize(b);
		} else if (sort === 'time') {
			r = rowTime(a).localeCompare(rowTime(b));
		} else {
			r = rowName(a).localeCompare(rowName(b));
		}
		if (r === 0) r = rowName(a).localeCompare(rowName(b));
		return r * sign;
	});

	rows.forEach(function (r) { tbody.appendChild(r); });
	if (upRow) tbody.insertBefore(upRow, tbody.firstChild);
}

function moveCaret(th, sort, order) {
	const caret = document.querySelector('thead a.icon');
	if (!caret || !th) return;
	th.insertBefore(caret, th.firstChild);
	const next = order === 'desc' ? 'asc' : 'desc';
	caret.setAttribute('href', '?sort=' + sort + '&order=' + next);
	const path = caret.querySelector('path:last-of-type');
	if (path) path.setAttribute('d', order === 'desc' ? CARET_DOWN : CARET_UP);
}

function initPage() {
	if (filterEl && !filterEl.value) {
		const p = new URL(window.location.href).searchParams.get('filter');
		if (p) filterEl.value = p;
	}
	applyFilter();

	let largest = 0;
	document.querySelectorAll('.size').forEach(function (el) {
		largest = Math.max(largest, Number(el.dataset.size || 0));
	});
	document.querySelectorAll('.size').forEach(function (el) {
		const size = Number(el.dataset.size || 0);
		const bar = el.querySelector('.sizebar-bar');
		if (bar && largest > 0) bar.style.width = (size / largest) * 100 + '%';
	});

	const qs = new URL(window.location.href).searchParams;
	if (qs.get('layout') === 'grid') setLayout('grid');

	document.querySelectorAll('time').forEach(function (el) {
		const d = new Date(el.getAttribute('datetime'));
		if (!isNaN(d)) el.textContent = d.toLocaleString();
	});
}

function setLayout(mode) {
	const listing = document.getElementById('listing');
	if (!listing) return;
	if (mode === 'grid') {
		listing.classList.add('grid');
		document.getElementById('layout-grid')?.classList.add('current');
		document.getElementById('layout-list')?.classList.remove('current');
	} else {
		listing.classList.remove('grid');
		document.getElementById('layout-list')?.classList.add('current');
		document.getElementById('layout-grid')?.classList.remove('current');
	}
	try {
		const qs = new URLSearchParams(window.location.search);
		if (mode === 'grid') qs.set('layout', 'grid');
		else qs.delete('layout');
		const s = qs.toString();
		window.history.replaceState(null, '', window.location.pathname + (s ? '?' + s : ''));
	} catch (e) {}
}

filterEl?.addEventListener('keyup', applyFilter);

document.querySelectorAll('thead a[href^="?sort="]').forEach(function (a) {
	a.addEventListener('click', function (e) {
		e.preventDefault();
		const p = new URLSearchParams(a.getAttribute('href').slice(1));
		const sort = p.get('sort') || 'name';
		const order = p.get('order') || 'asc';
		sortRows(sort, order);
		moveCaret(a.closest('th'), sort, order);
		try {
			const qs = new URLSearchParams(window.location.search);
			qs.set('sort', sort);
			qs.set('order', order);
			window.history.replaceState(null, '', window.location.pathname + '?' + qs.toString());
		} catch (err) {}
	});
});

document.getElementById('layout-list')?.addEventListener('click', function (e) {
	e.preventDefault();
	setLayout('list');
});
document.getElementById('layout-grid')?.addEventListener('click', function (e) {
	e.preventDefault();
	setLayout('grid');
});
window.addEventListener('load', initPage);
// @license-end
