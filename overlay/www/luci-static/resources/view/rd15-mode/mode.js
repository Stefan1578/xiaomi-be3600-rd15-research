'use strict';
/* SPDX-License-Identifier: GPL-2.0-only */
'require view';
'require rpc';
'require ui';

var runMode = rpc.declare({
	object: 'file',
	method: 'exec',
	params: [ 'command', 'params' ],
	expect: { code: 0, stdout: '', stderr: '' }
});

return view.extend({
	load: function() {
		return runMode('/usr/sbin/rd15-mode-apply', [ 'status' ])
			.catch(function() { return { stdout: 'router' }; });
	},
	render: function(data) {
		var current = data && data.stdout ? data.stdout.trim() : 'router';
		var mode = E('select', { 'class': 'cbi-input-select' }, [
			E('option', { value: 'router', selected: current === 'router' }, 'Router'),
			E('option', { value: 'ap', selected: current === 'ap' }, 'Punto di accesso')
		]);
		var status = E('p', { 'class': 'alert-message info' },
			('Modalità attuale: %s').format(current === 'ap' ? 'PUNTO DI ACCESSO' : 'ROUTER'));
		var apply = E('button', { 'class': 'btn cbi-button cbi-button-action' }, 'Applica modalità');
		apply.addEventListener('click', function(ev) {
			ev.preventDefault();
			var selected = mode.value;
			ui.showModal('Conferma modalità di rete', [
				E('p', 'Le interfacce di rete verranno riconfigurate. La connessione di gestione potrebbe interrompersi. Prima verrà salvato un backup.'),
				E('p', selected === 'router'
					? 'Router: WAN sulla porta 4 via DHCP; LAN sulle porte 1–3 a 192.168.50.1/24 con server DHCP, NAT e firewall.'
					: 'Punto di accesso: tutte le porte Ethernet in bridge; indirizzo di gestione assegnato dal DHCP a monte; server DHCP locale disabilitato.'),
				E('div', { 'class': 'right' }, [
					E('button', { 'class': 'btn', 'click': ui.hideModal }, 'Annulla'),
					E('button', { 'class': 'btn cbi-button cbi-button-negative', 'click': function() {
						ui.hideModal();
						apply.disabled = true;
						runMode('/usr/sbin/rd15-mode-apply', [ selected ])
							.then(function(res) {
								ui.addNotification(null, E('p', res.stdout || 'Modalità salvata.'), 'info');
								status.textContent = ('Modalità selezionata: %s. Ricollegarsi usando le nuove impostazioni di rete.').format(selected === 'ap' ? 'PUNTO DI ACCESSO' : 'ROUTER');
							})
							.catch(function(err) {
								ui.addNotification(null, E('p', ('Impossibile applicare la modalità: %s').format(err)), 'error');
							})
							.finally(function() { apply.disabled = false; });
					} }, 'Conferma')
				])
			]);
		});
		return E('div', { 'class': 'cbi-map' }, [
			E('h2', {}, 'Xiaomi BE3600 RD15 — Modalità operativa'),
			status,
			E('p', {}, 'Passa tra modalità router e punto di accesso. Prima di ogni cambio vengono salvate le configurazioni correnti di rete, DHCP, firewall e Wi-Fi.'),
			E('div', { 'class': 'cbi-section' }, [
				E('div', { 'class': 'cbi-value' }, [
					E('label', { 'class': 'cbi-value-title' }, 'Modalità operativa'),
					E('div', { 'class': 'cbi-value-field' }, [ mode ])
				]),
				apply
			]),
			E('div', { 'class': 'alert-message warning' },
				'Modalità router: porta 4 WAN (DHCP), porte 1–3 LAN (192.168.50.1/24). Modalità punto di accesso: tutte e quattro le porte sono in bridge e l’indirizzo di gestione arriva dal DHCP a monte.')
		]);
	},
	handleSaveApply: null,
	handleSave: null,
	handleReset: null
});
