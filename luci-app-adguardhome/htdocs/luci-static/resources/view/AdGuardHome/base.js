'use strict';
'require fs';
'require uci';
'require ui';
'require dom';
'require poll';
'require form';
'require view';
'require view.AdGuardHome.common as common';

var FILES = common.FILES;

var SELECT_ARROW_SVG = 'url("data:image/svg+xml;charset=utf-8,%3Csvg xmlns=\'http://www.w3.org/2000/svg\' width=\'12\' height=\'8\'%3E%3Cpath d=\'M0 0h12L6 8z\' fill=\'%23000000\'/%3E%3C/svg%3E")';

/* ---------------------------------------------------------------------------
 * 页面数据采集
 * ------------------------------------------------------------------------- */

async function getCoreInfo() {
	var binpath = uci.get('AdGuardHome', 'AdGuardHome', 'binpath') || '/usr/bin/AdGuardHome';
	var configpath = uci.get('AdGuardHome', 'AdGuardHome', 'configpath') || '/etc/AdGuardHome.yaml';
	var httpport = uci.get('AdGuardHome', 'AdGuardHome', 'httpport') || '3000';
	var workdir = uci.get('AdGuardHome', 'AdGuardHome', 'workdir') || '/etc/AdGuardHome';
	var logfile = uci.get('AdGuardHome', 'AdGuardHome', 'logfile') || '';

	var missing = [];
	var configExists = await common.fileExists(configpath);
	if (!configExists)
		missing.push(_('no config'));

	var binExists = await common.fileExists(binpath);
	var version = '';

	if (!binExists) {
		missing.push(_('no core'));
	}
	else {
		var out = await common.getVersion(binpath);
		var m = out.match(/version\s+([^,\n]+)/);
		version = m ? m[1].trim() : '';
		if (version === '')
			version = _('core error');
	}

	var dnsPort = '?';
	if (configExists) {
		var cfg = await common.readFile(configpath);
		var dm = cfg.match(/^dns:\s*$/m);
		if (dm) {
			var pm = cfg.slice(dm.index).match(/^\s*port:\s*(\S+)/m);
			if (pm)
				dnsPort = pm[1];
		}
	}

	var gfw = await common.gfwState(configpath);
	var gfwSaved = uci.get('AdGuardHome', 'AdGuardHome', 'gfwmode') || '';
	var gfwMode = gfwSaved || gfw.mode;

	/* 下载加速：老配置没有 mirror 选项，按 update_mirror 反推 */
	var mirror = uci.get('AdGuardHome', 'AdGuardHome', 'mirror') || '';
	var um = uci.get('AdGuardHome', 'AdGuardHome', 'update_mirror') || '';
	if (!mirror) {
		if (!um)
			mirror = 'auto';
		else if (um === 'https://gh-proxy.com/')
			mirror = 'gh-proxy';
		else if (um === 'https://ghfast.top/')
			mirror = 'ghfast';
		else if (um === 'https://github.chenc.dev/')
			mirror = 'github.chenc.dev';
		else if (um === 'https://g.z321.cc.cd/')
			mirror = 'g.z321.cc.cd';
		else if (um === 'https://ghp.keleyaa.com/')
			mirror = 'ghp.keleyaa.com';
		else if (um === 'https://xsadwsd.kdns.fr/')
			mirror = 'xsadwsd.kdns.fr';
		else if (um === 'https://777.z321.cc.cd/')
			mirror = '777.z321.cc.cd';
		else if (um === 'https://git.yylx.win/')
			mirror = 'git.yylx.win';
		else if (um === 'https://gh.acmsz.top/')
			mirror = 'gh.acmsz.top';
		else if (um === 'https://gh.jjj.gv.uy/')
			mirror = 'gh.jjj.gv.uy';
		else if (um === 'https://g.blfrp.cn/')
			mirror = 'g.blfrp.cn';
		else if (um === 'https://gh-proxy.tatalvpai.vip/')
			mirror = 'tatalvpai';
		else
			mirror = 'custom';
	}

	return {
		binpath: binpath,
		configpath: configpath,
		httpport: httpport,
		workdir: workdir,
		logfile: logfile,
		versionStr: (version ? version + ' ' : '') + missing.join(' '),
		binExists: binExists,
		configExists: configExists,
		dnsPort: dnsPort,
		gfw: gfw,
		gfwMode: gfwMode,
		mirror: mirror
	};
}

/* ---------------------------------------------------------------------------
 * “升级核心”组件
 * ------------------------------------------------------------------------- */

var UpdateCore = form.DummyValue.extend({
	renderWidget: function(section_id, option_index, cfgvalue) {
		var logPos = 0;
		var reverse = false;
		var pollFn = null;

		function stopPolling() {
			if (pollFn) {
				poll.remove(pollFn);
				pollFn = null;
			}
		}

		var updateBtn = E('button', {
			'class': 'btn cbi-button cbi-button-apply',
			'id': 'apply_update_button',
			'style': 'margin-right:10px'
		}, [ _('Update core version') ]);

		var forceBtn = E('button', {
			'class': 'btn cbi-button cbi-button-apply',
			'id': 'apply_forceupdate_button',
			'style': 'display:none'
		}, [ _('Force update') ]);

		var ta = E('textarea', {
			'id': 'cbid.logview.1.conf',
			'class': 'cbi-input-textarea',
			'style': 'width:100%;display:block',
			'rows': '5',
			'cols': '60',
			'readonly': 'readonly'
		});

		var reverseCb = E('input', {
			'type': 'checkbox',
			'id': 'reversetag',
			'style': 'vertical-align:middle;height:auto'
		});

		var logView = E('div', { 'id': 'logview', 'style': 'display:none' }, [
			reverseCb, _('reverse'), ta
		]);

		reverseCb.addEventListener('click', function() {
			ta.value = ta.value.split('\n').reverse().join('\n');
			reverse = !reverse;
		});

		function finish() {
			stopPolling();

			return common.helper([ 'log-since', FILES.updateLog, String(logPos) ]).then(function(res) {
				var data = res.stdout || '';
				if (data) {
					logPos += new TextEncoder().encode(data).length;
					if (reverse)
						ta.value = data.split('\n').reverse().join('\n') + ta.value;
					else
						ta.value += data;
				}
			}).catch(function() {}).then(function() {
				updateBtn.disabled = false;
				return common.fileExists(FILES.updateFailed).then(function(failed) {
					updateBtn.textContent = failed ? _('Update failed') : _('Updated');
				});
			});
		}

		function pollCheck() {
			logView.style.display = 'block';
			stopPolling();

			pollFn = L.bind(function() {
				return common.helper([ 'log-since', FILES.updateLog, String(logPos) ]).then(function(res) {
					var data = res.stdout || '';
					if (data === '')
						return common.fileExists(FILES.updateRunning).then(function(running) {
							if (!running)
								return finish();
						});

					logPos += new TextEncoder().encode(data).length;

					if (reverse)
						ta.value = data.split('\n').reverse().join('\n') + ta.value;
					else
						ta.value += data;
				}).catch(function() {});
			}, this);

			poll.add(pollFn, 3);
		}

		function startUpdate(force) {
			logPos = 0;
			ta.value = '';
			updateBtn.disabled = true;
			updateBtn.textContent = _('Check...');
			forceBtn.style.display = 'inline';

			common.helper([ 'update-start', force ? 'force' : '' ]).catch(function() {});
			pollCheck();
		}

		updateBtn.addEventListener('click', function() { startUpdate(false); });
		forceBtn.addEventListener('click', function() { startUpdate(true); });

		var nodes = [ updateBtn, forceBtn, logView ];

		Promise.all([
			common.fileExists(FILES.updateRunning),
			common.fileExists(FILES.updateFailed)
		]).then(function(res) {
			if (res[0] || res[1]) {
				updateBtn.disabled = true;
				updateBtn.textContent = _('Check...');
				forceBtn.style.display = 'inline';
				pollCheck();
			}
		});

		return E('div', {}, nodes);
	}
});

/* ---------------------------------------------------------------------------
 * “修改管理密码”组件
 * ------------------------------------------------------------------------- */

function loadScript(url) {
	return new Promise(function(resolve, reject) {
		var s = E('script', { 'src': url });
		s.addEventListener('load', resolve);
		s.addEventListener('error', reject);
		document.head.appendChild(s);
	});
}

var ChpassValue = form.Value.extend({
	/* 不回显 UCI 中残留的旧哈希，密码框始终从空白开始 */
	cfgvalue: function() {
		return '';
	},

	renderWidget: function(section_id, option_index, cfgvalue) {
		var self = this;
		var input = form.Value.prototype.renderWidget.apply(this, arguments);

		var btn = E('button', {
			'class': 'btn cbi-button cbi-button-apply',
			'type': 'button'
		}, [ _('Load culculate model') ]);

		btn.addEventListener('click', function(ev) {
			var b = ev.currentTarget;

			/* 第一次点击：加载 bcrypt 库，按钮变成“计算” */
			if (typeof window.TwinBcrypt === 'undefined') {
				b.disabled = true;
				b.textContent = _('loading...');
				return loadScript(L.resource('twin-bcrypt.min.js')).then(function() {
					b.textContent = _('Culculate');
					b.disabled = false;
				}).catch(function() {
					b.textContent = _('Load culculate model');
					b.disabled = false;
				});
			}

			/* 输入框可能带 widget. 前缀，按 hashpass 后缀取当前控件 */
			var lv = document.querySelector('input[id*="AdGuardHome.AdGuardHome.hashpass"]')
				|| btn.closest('[data-agh-chpass]').querySelector('input');

			if (!lv || !lv.value)
				return;

			/* 已经是 bcrypt 哈希就不再重复计算 */
			if (/^\$2[aby]\$/.test(lv.value)) {
				b.style.display = 'none';
				return;
			}

			b.disabled = true;
			lv.value = window.TwinBcrypt.hashSync(lv.value);
			lv.dispatchEvent(new Event('change', { bubbles: true }));
			b.style.display = 'none';
		});

		var wrap = E('div', {}, [ input, E('div', { 'style': 'margin-top:8px' }, [ btn ]) ]);
		wrap.setAttribute('data-agh-chpass', '1');
		return wrap;
	}
});

/* ---------------------------------------------------------------------------
 * 路径校验：只校验，不产生任何副作用
 * ------------------------------------------------------------------------- */

function pathNotDirValidator() {
	return function(section_id, value) {
		var self = this;

		/* 只校验，不删除任何东西。路径不存在是正常的（新建文件），
		 * 只有“已存在且是目录”才拦下来。 */
		return fs.stat(value).then(function(st) {
			return st;
		}, function() {
			return null;
		}).then(function(st) {
			if (st && st.type === 'directory') {
				var msg = _('Path is a directory:') + ' ' + value;
				ui.addNotification(null, E('p', [ msg ]), 'error');
				throw new Error(msg);
			}
			return form.Value.prototype.write.call(self, section_id, value);
		});
	};
}

function pathNotFileValidator() {
	return function(section_id, value) {
		var self = this;

		return fs.stat(value).then(function(st) {
			return st;
		}, function() {
			return null;
		}).then(function(st) {
			if (st && st.type === 'file') {
				var msg = _('Path is a file:') + ' ' + value;
				ui.addNotification(null, E('p', [ msg ]), 'error');
				throw new Error(msg);
			}
			return form.Value.prototype.write.call(self, section_id, String(value || '').replace(/\/$/, ''));
		});
	};
}

/* ---------------------------------------------------------------------------
 * 视图
 * ------------------------------------------------------------------------- */


return view.extend({
	load: function() {
		return uci.load('AdGuardHome').then(function() {
			return getCoreInfo();
		});
	},


	render: function(info) {
		var m, s, o;

		m = new form.Map('AdGuardHome', _('AdGuard Home'),
			_('Free and open source, powerful network-wide ads & trackers blocking DNS server.'));

		/* ---- 状态横幅 ---- */
		var statusP = E('p', { 'id': 'AdGuardHome_status' }, E('em', _('Collecting data...')));

		function buildStatus(running, redirected) {
			if (running) {
				var url = window.location.protocol.toLowerCase() + '//' +
					window.location.hostname + ':' + info.httpport;

				return E([
					E('em', [ E('b', { 'style': 'color:green' }, 'AdGuardHome ' + _('RUNNING')) ]),
					E('em', [ ' ', E('b', { 'style': redirected ? 'color:green' : 'color:red' },
						redirected ? _('Redirected') : _('Not redirect')), ' ' ]),
					E('input', {
						'class': 'cbi-button cbi-button-reload',
						'type': 'button',
						'value': '  ' + _('Open Web Interface'),
						'click': function() { window.open(url); }
					})
				]);
			}

			return E([
				E('em', [ E('b', { 'style': 'color:red' }, 'AdGuardHome ' + _('NOT RUNNING')) ]),
				E('em', [ E('b', { 'style': 'color:red' }, _('Not redirect')) ])
			]);
		}

		function updateStatus() {
			return common.isRunning().then(function(running) {
				if (!running)
					return buildStatus(false, false);

				return common.readFile(FILES.redirectFlag).then(function(flag) {
					return buildStatus(true, String(flag).trim() === '1');
				});
			}).then(function(node) {
				dom.content(statusP, node);
			}).catch(function() {
				dom.content(statusP, buildStatus(false, false));
			});
		}

		poll.add(updateStatus, 2);

		/* 保存并应用后立即刷新一次状态，不用等下一轮轮询 */
		document.addEventListener('click', function(ev) {
			var el = ev.target && ev.target.closest ? ev.target.closest('li, button, a') : null;
			if (el && /保存并应用/.test(el.textContent || '')) {
				window.setTimeout(updateStatus, 1200);
				window.setTimeout(updateStatus, 4000);
			}
		}, true);

		/* ---- 状态横幅（作为表单 section，重新渲染时不会丢） ---- */
		var sStatus = m.section(form.NamedSection, 'AdGuardHome', 'AdGuardHome');
		sStatus.anonymous = true;
		var oStatus = sStatus.option(form.DummyValue, '_agh_status');
		oStatus.rawhtml = true;
		oStatus.cfgvalue = function() {
			return E('fieldset', { 'class': 'cbi-section' }, statusP);
		};

		/* ---- 表单 ---- */
		s = m.section(form.NamedSection, 'AdGuardHome', 'AdGuardHome');
		s.tab('basic', _('Main Config'));
		s.tab('core', _('Core Config'));
		s.tab('other', _('Other Config'));

		/* 主要设置 */
		o = s.taboption('basic', form.Flag, 'enabled', _('Enable'));
		o.default = '0';
		o.rmempty = false;

		o = s.taboption('basic', form.Flag, 'waitonboot', _('Start up only when the network is normal'));
		o.default = '1';
		o.rmempty = false;

		o = s.taboption('basic', form.Value, 'httpport', _('Browser management port'));
		o.placeholder = '3000';
		o.default = '3000';
		o.datatype = 'port';
		o.rmempty = false;

		o = s.taboption('basic', form.ListValue, 'core_version', _('Core Version'));
		o.value('latest', _('Latest Version'));
		o.value('beta', _('Beta Version'));
		o.default = 'latest';

		o = s.taboption('basic', UpdateCore, 'restart', _('Upgrade Core'));
		o.rmempty = true;
		o.write = function() {};
		o.remove = function() {};
		o.description = _('Current core version:') +
			'<strong><font id="updateversion" color="green">' + info.versionStr + '</font></strong>';

		o = s.taboption('basic', form.ListValue, 'redirect', _('Redirect mode'));
		o.value('none', _('none'));
		o.value('dnsmasq-upstream', _('Run as dnsmasq upstream server'));
		o.value('redirect', _('Redirect 53 port to AdGuardHome'));
		o.value('exchange', _('Use port 53 replace dnsmasq'));
		o.default = 'none';
		o.rmempty = true;

		o = s.taboption('basic', ChpassValue, 'hashpass', _('Change management password'),
			_('Enter the new password, click "Load culculate model" then "Culculate", finally save/apply'));
		o.default = '';
		o.datatype = 'string';
		o.rmempty = true;

		/* 内核设置 */
		o = s.taboption('core', form.Value, 'binpath', _('Bin Path'),
			_('AdGuardHome Bin path if no bin will auto download'));
		o.default = '/usr/bin/AdGuardHome';
		o.datatype = 'string';
		o.rmempty = false;
		o.write = pathNotDirValidator();

		o = s.taboption('core', form.ListValue, 'upxflag', _('use upx to compress bin after download'),
			_('bin use less space,but may have compatibility issues'));
		o.value('', _('none'));
		o.value('-1', _('compress faster'));
		o.value('-9', _('compress better'));
		o.value('--best', _('compress best(can be slow for big files)'));
		o.value('--brute', _('try all available compression methods & filters [slow]'));
		o.value('--ultra-brute', _('try even more compression variants [very slow]'));
		o.default = '';
		o.rmempty = true;

		o = s.taboption('core', form.Value, 'configpath', _('Config Path'), _('AdGuardHome config path'));
		o.default = '/etc/AdGuardHome.yaml';
		o.datatype = 'string';
		o.rmempty = false;
		o.write = pathNotDirValidator();

		o = s.taboption('core', form.Value, 'workdir', _('Work dir'),
			_('AdGuardHome work dir include rules,audit log and database'));
		o.default = '/etc/AdGuardHome';
		o.datatype = 'string';
		o.rmempty = false;
		o.write = pathNotFileValidator();

		o = s.taboption('core', form.Value, 'logfile', _('Runtime log file'),
			_('AdGuardHome runtime log file; \'syslog\' writes to system log; empty disables logging'));
		o.datatype = 'string';
		o.rmempty = true;
		o.write = pathNotDirValidator();

		/* 下载加速：auto 测速选最快，手动选择只用所选站点。 */
		o = s.taboption('core', form.ListValue, 'mirror', _('Download acceleration'),
			_('Auto detects and uses the fastest mirror; a manual choice always uses that mirror'));
		o.value('auto', _('Auto (built-in mirrors)'));
		o.value('gh-proxy', 'gh-proxy.com');
		o.value('ghfast', 'ghfast.top');
		o.value('github.chenc.dev', 'github.chenc.dev');
		o.value('g.z321.cc.cd', 'g.z321.cc.cd');
		o.value('ghp.keleyaa.com', 'ghp.keleyaa.com');
		o.value('xsadwsd.kdns.fr', 'xsadwsd.kdns.fr');
		o.value('777.z321.cc.cd', '777.z321.cc.cd');
		o.value('git.yylx.win', 'git.yylx.win');
		o.value('gh.acmsz.top', 'gh.acmsz.top');
		o.value('gh.jjj.gv.uy', 'gh.jjj.gv.uy');
		o.value('g.blfrp.cn', 'g.blfrp.cn');
		o.value('tatalvpai', 'gh-proxy.tatalvpai.vip');
		o.default = info.mirror;
		o.rmempty = false;

		/* 其它设置 */
		o = s.taboption('other', form.DynamicList, 'upprotect', _('Keep files when system upgrade'));
		o.value('$binpath', _('core bin'));
		o.value('$configpath', _('config file'));
		o.value('$logfile', _('log file'));
		o.value('$workdir/data/sessions.db', _('sessions.db'));
		o.value('$workdir/data/stats.db', _('stats.db'));
		o.value('$workdir/data/querylog.json', _('querylog.json'));
		o.value('$workdir/data/filters', _('filters'));
		o.rmempty = true;

		var backupfile = s.taboption('other', form.DynamicList, 'backupfile',
			_('Backup workdir files when shutdown'), _('Will be restore when workdir/data is empty'));
		backupfile.value('filters', 'filters');
		backupfile.value('stats.db', 'stats.db');
		backupfile.value('querylog.json', 'querylog.json');
		backupfile.value('sessions.db', 'sessions.db');

		var backupwdpath = s.taboption('other', form.Value, 'backupwdpath', _('Backup workdir path'));
		backupwdpath.default = '/etc/AdGuardHome';
		backupwdpath.datatype = 'string';
		backupwdpath.rmempty = false;
		backupwdpath.write = pathNotFileValidator();

		[ 'filters', 'stats.db', 'querylog.json', 'sessions.db' ].forEach(function(name) {
			backupwdpath.depends('backupfile', name);
		});

		fs.list(info.workdir + '/data').then(function(entries) {
			for (var i = 0; i < entries.length; i++) {
				var name = entries[i].name;
				if ([ 'filters', 'stats.db', 'querylog.json', 'sessions.db' ].indexOf(name) >= 0)
					continue;
				backupfile.value(name, name);
				backupwdpath.depends('backupfile', name);
			}
		}).catch(function() {});

		o = s.taboption('other', form.DynamicList, 'crontab', _('Crontab task'),
			_('Please change time and args in crontab'));
		o.value('autohost', _('Auto update ipv6 hosts and restart AdGuardHome'));
		o.value('autogfw', _('Auto update gfwlist and restart AdGuardHome'));
		o.value('autogfwipset', _('Auto update ipset list and restart AdGuardHome'));

		/* ---- GFW 列表：一个模式选择 + 状态 + 一个同步按钮 ---- */
		var gfwDesc = _('Currently active:') + ' ';
		if (info.gfw.mode === 'upstream')
			gfwDesc += _('Upstream DNS split') + ' (' + info.gfw.rules + ' ' + _('rules') + ')';
		else if (info.gfw.mode === 'ipset')
			gfwDesc += _('IPSET split') + ' (' + info.gfw.rules + ' ' + _('rules') + ')';
		else
			gfwDesc += _('none');

		o = s.taboption('other', form.ListValue, 'gfwmode', _('GFW list mode'), gfwDesc);
		o.value('none', _('none'));
		o.value('upstream', _('Upstream DNS split'));
		o.value('ipset', _('IPSET split'));
		o.default = info.gfwMode || 'none';
		o.rmempty = false;

		o = s.taboption('other', form.Value, 'gfwupstream', _('Gfwlist upstream dns server'),
			_('Only used in Upstream DNS split mode'));
		o.default = 'tcp://208.67.220.220:5353';
		o.datatype = 'string';
		o.rmempty = true;
		o.depends('gfwmode', 'upstream');

		o = s.taboption('other', form.Button, 'gfwsync', _('Apply GFW list now'),
			_('Runs in background using the saved mode; list refresh needs network access'));
		o.inputtitle = _('Sync');
		o.write = function() {};
		o.remove = function() {};
		o.onclick = function(ev) {
			ev.preventDefault();
			var btn = ev.currentTarget;
			btn.disabled = true;
			btn.textContent = _('Syncing...');

			common.helper([ 'gfw-sync' ]).catch(function() {});
			window.setTimeout(function() { location.reload(); }, 2500);
			return false;
		};

		return m.render().then(function(node) {
			/* 状态横幅放在标题/说明之后、表单之前 */
			var wrap = E('div', {}, [].concat(node));

			/* 去掉多选下拉里的“自定义输入”行，只保留预设选项 */
			Array.prototype.forEach.call(wrap.querySelectorAll('.cbi-dropdown'), function(dd) {
				if (dd.__aghStripped)
					return;
				dd.__aghStripped = true;
				dd.style.position = 'relative';
				var arrow = dd.querySelector('.open');
				if (arrow) {
					/* 和主题 select 用同一个 12x8 的 SVG 箭头 */
					arrow.style.cssText += 'position:absolute;right:12px;top:50%;transform:translateY(-50%);' +
						'width:12px;height:8px;margin:0;padding:0;border:0;font-size:0;' +
						'background-repeat:no-repeat;background-position:center;background-size:12px 8px;';
					arrow.style.backgroundImage = SELECT_ARROW_SVG;
				}
				var clean = function() {
					Array.prototype.forEach.call(dd.querySelectorAll('ul.dropdown > li'), function(li) {
						if (li.hasAttribute('unselectable') && li.querySelector('input[type="text"]'))
							li.parentNode.removeChild(li);
					});
					/* 占位符不要 -- 前缀 */
					Array.prototype.forEach.call(dd.querySelectorAll('li[placeholder]'), function(li) {
						li.textContent = li.textContent.replace(/^--\s*/, '').replace(/\s*--$/, '');
					});
				};
				dd.addEventListener('click', function() { window.setTimeout(clean, 0); });
				new MutationObserver(function() { window.setTimeout(clean, 0); })
					.observe(dd, { childList: true, subtree: true });
				clean();
			});

			return wrap;
		});
	},

});
