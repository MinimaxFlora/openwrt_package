'use strict';
'require baseclass';
'require fs';
'require rpc';

/*
 * AdGuardHome 视图共享工具。
 *
 * 设计约束（照 OpenWrt LuCI 的常规做法）：
 *  - 不申请 `/bin/sh` 的 exec 权限，也不在浏览器侧拼 shell 命令；
 *  - 需要 root 权限的动作全部收敛到 `/usr/share/AdGuardHome/luci-helper.sh`
 *    的固定子命令里，ACL 只授权这一个脚本和少数固定路径；
 *  - 读文件/列目录用 ubus 的 file.read / file.list（受 ACL 路径约束）。
 */

var callServiceList = rpc.declare({
	object: 'service',
	method: 'list',
	params: [ 'name' ],
	expect: { '': {} }
});

return baseclass.extend({
	FILES: {
		helper: '/usr/share/AdGuardHome/luci-helper.sh',
		template: '/usr/share/AdGuardHome/AdGuardHome_template.yaml',
		updateLog: '/tmp/AdGuardHome_update.log',
		updateRunning: '/var/run/update_core',
		updateFailed: '/var/run/update_core_error',
		redirectFlag: '/var/run/AdGredir',
		tmpConfig: '/tmp/AdGuardHometmpconfig.yaml'
	},

	/** 运行 luci-helper.sh 的某个子命令 */
	helper: function(args) {
		return fs.exec(this.FILES.helper, args || []);
	},

	/**
	 * 路径是否存在（目录也算）。
	 * @param {string} path
	 * @returns {Promise<boolean>}
	 */
	fileExists: function(path) {
		return fs.stat(path).then(function() {
			return true;
		}).catch(function() {
			return false;
		});
	},

	/**
	 * 读取文件内容，读不到时返回空串。
	 * @param {string} path
	 * @returns {Promise<string>}
	 */
	readFile: function(path) {
		return fs.read(path).then(function(data) {
			return data || '';
		}).catch(function() { return ''; });
	},

	/**
	 * 服务是否在运行（ubus service list，和 mosdns 等应用一致）。
	 * @returns {Promise<boolean>}
	 */
	isRunning: function() {
		return callServiceList('AdGuardHome').then(function(res) {
			var instances = (res && res.AdGuardHome && res.AdGuardHome.instances) || {};

			return Object.keys(instances).some(function(name) {
				return instances[name].running;
			});
		}).catch(function() { return false; });
	},

	/**
	 * 读取内核版本。
	 * @param {string} binpath
	 * @returns {Promise<string>}
	 */
	getVersion: function(binpath) {
		return this.helper([ 'version', binpath ]).then(function(res) {
			return (res.stdout || '').trim();
		}).catch(function() { return ''; });
	},

	/**
	 * GFW 规则当前落地状态。
	 * @param {string} configpath
	 * @returns {Promise<{mode:string, rules:number}>}
	 */
	gfwState: function(configpath) {
		return this.helper([ 'gfw-state', configpath ]).then(function(res) {
			var parts = (res.stdout || '').trim().split(/\s+/);
			return {
				mode: parts[0] || 'none',
				rules: parseInt(parts[1], 10) || 0
			};
		}).catch(function() {
			return { mode: 'none', rules: 0 };
		});
	}
});
