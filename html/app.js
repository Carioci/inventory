const Inventory = {
	MaxSlots: 44,
	MaxTrunkSlots: 30,
	ChestSlots: 42,
}

// Sursa imaginilor (aceeasi ca in vrp_inventory)
const IMAGE_URL = "https://raw.githubusercontent.com/smirgelboss-sys/images-inv/main/";

function itemImage(name) {
	let split = (name || "").split("|");
	if (split[0] === "wbody") return split[1];
	if (split[0] === "wammo") return "ammo";
	return split[0];
}

let currentType = "normal"
let currentPlayerInfo = null
let currentIsInVehicle = false
let currentIsShop = false
let selectedItem = false
let isOpen = false
let pendingChestData = null
let shopTransactionPending = false

function playDropSound() {
	try {
		var ctx = new (window.AudioContext || window.webkitAudioContext)();
		var osc = ctx.createOscillator();
		var gain = ctx.createGain();
		osc.connect(gain);
		gain.connect(ctx.destination);
		osc.frequency.value = 600;
		gain.gain.value = 0.08;
		osc.start();
		gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + 0.08);
		osc.stop(ctx.currentTime + 0.08);
	} catch (e) {}
}

function dragHelper() {
	var h = $(this).clone();
	h.css({ width: '77.41px', height: '77.41px', position: 'absolute' });
	return h;
}

async function post(url, data) {
	const response = await fetch(`https://${GetParentResourceName()}/${url}`, {
		method: 'POST',
		headers: { 'Content-Type': 'application/json' },
		body: data
	});
	return await response.json();
}

function updateWeightSegments(container, percent) {
	let segments = $(container).find('.wseg');
	let filledCount = Math.floor((percent / 100) * 7);
	segments.removeClass('filled partial empty');
	segments.each(function (i) {
		if (i < filledCount) {
			$(this).addClass('filled');
		} else if (i === filledCount && filledCount < 7) {
			$(this).addClass('partial');
		} else {
			$(this).addClass('empty');
		}
	});
}

let prompt_onclose = function () { }

function InventoryPrompt(Title, itemNumber, pricePerUnit) {
	return new Promise((resolve, reject) => {
		$('#prompt-input').val('');
		$('#prompt-title').text(Title);
		$('#prompt-description').text("CANTITATE ITEM " + itemNumber + "X");
		if (pricePerUnit) {
			$('#prompt-price').html('PRET: $<span id="prompt-price-unit">' + Number(pricePerUnit).toLocaleString() + '</span> x <span id="prompt-price-qty">1</span> = $<span id="prompt-price-total">' + Number(pricePerUnit).toLocaleString() + '</span>').show();
			$('#prompt-input').off('input').on('input', function() {
				let qty = parseInt($(this).val()) || 1;
				if (qty < 1) qty = 1;
				$('#prompt-price-qty').text(qty);
				$('#prompt-price-total').text(Number(pricePerUnit * qty).toLocaleString());
			});
		} else {
			$('#prompt-price').hide();
		}
		$('.prompt-wrapper').css('display', 'flex').addClass('visible');
		setTimeout(() => $('#prompt-input').trigger('focus'), 0);
		prompt_onclose = function () { resolve(0); }
		$(document).off("click", '#prompt-button').on("click", '#prompt-button', async function (event) {
			event.preventDefault();
			let value = $('#prompt-input').val();
			$('.prompt-wrapper').removeClass('visible').css('display', 'none');
			$('#prompt-price').hide();
			$('#prompt-input').off('input');
			resolve(value);
			prompt_onclose = function () { };
		});
	})
}

let openItemSelector = (oneItem, itemName, itemDesc, itemWeight, itemAmount, dom) => {
	selectedItem = { amount: itemAmount, item: oneItem, label: itemName };
	let element = $('.iteminfo-container');
	let itemOffset = $(dom).offset();
	element.css('top', itemOffset.top);
	let leftOffset = itemOffset.left + 100;
	if (leftOffset + element.width() > $(window).width()) {
		leftOffset = $(window).width() - element.width() - 20;
	}
	element.css('left', leftOffset);
	$("#iteminfo-name").text(itemName);
	$("#iteminfo-desc").text(itemDesc);
	$("#iteminfo-weight").text(itemWeight);
}

function setupItemGridDroppable() {
	$(".item-grid .item-box").droppable({
		hoverClass: 'button-hover',
		drop: async function (event, ui) {
			if (shopTransactionPending) return;
			var toContainer = $(this).closest('[data-inventory]');
			var fromContainer = ui.draggable.closest('[data-inventory]');
			var toinventory = toContainer.attr('data-inventory') || "other";
			var frominventory = fromContainer.attr('data-inventory') || "player";
			let ownedAmm = parseInt(ui.draggable.children(".item-amount").text()) || 1;
			let itemName = ui.draggable.data('name');

			if ($(this).data('name') == undefined) {
				playDropSound();
				if (frominventory == 'player' && toinventory == 'other') {
					var amount = 1;
					if (ownedAmm > 1) {
						let obj = await InventoryPrompt("SELECTEAZĂ CANTITATEA", ownedAmm);
						amount = parseInt(obj) || 1;
					}
					if (amount > 0) {
						optimisticTransfer(ui.draggable, $(this), amount);
						$.post('https://' + GetParentResourceName() + '/SetInventoryData', JSON.stringify({
							frominventory: "player", toinventory: "other",
							isPlayer: currentPlayerInfo, item: itemName, amount: amount
						}))
					}
				} else if (frominventory == 'other' && toinventory == 'player') {
					var amount = 1;
					if (currentIsShop) {
						shopTransactionPending = true;
						let itemPrice = ui.draggable.data('price') || 0;
						let obj = await InventoryPrompt("CUMPARĂ " + (ui.draggable.data('label') || itemName).toUpperCase(), ownedAmm, itemPrice);
						amount = parseInt(obj) || 0;
					} else if (ownedAmm > 1) {
						let obj = await InventoryPrompt("SELECTEAZĂ CANTITATEA", ownedAmm);
						amount = parseInt(obj) || 1;
					}
					if (amount > 0) {
						if (currentIsShop) {
							try {
								await $.post('https://' + GetParentResourceName() + '/BuyItem', JSON.stringify({
									item: itemName, amount: amount
								}))
							} finally {
								shopTransactionPending = false;
							}
						} else {
							optimisticTransfer(ui.draggable, $(this), amount);
							$.post('https://' + GetParentResourceName() + '/SetInventoryData', JSON.stringify({
								frominventory: "other", toinventory: "player",
								isPlayer: currentPlayerInfo, item: itemName, amount: amount
							}))
						}
					}
					if (currentIsShop) shopTransactionPending = false;
				} else if (frominventory == 'quick' && toinventory == 'player') {
					let fromSlot = ui.draggable.attr('data-utilitati-slot');
					$.post('https://' + GetParentResourceName() + '/UnequipItem', JSON.stringify({ tip: fromSlot, name: itemName }))
				}
			}
		}
	});
}

function optimisticTransfer(fromSlot, toSlot, amount) {
	var itemName = fromSlot.data('name');
	var itemLabel = fromSlot.data('label');
	var itemDesc = fromSlot.data('description');
	var itemWeight = fromSlot.data('weight');
	var fromAmount = parseInt(fromSlot.find('.item-amount').text()) || 1;
	var newFromAmount = fromAmount - amount;

	if (newFromAmount <= 0) {
		fromSlot.attr('data-name', '').attr('data-label', '').attr('data-description', '').attr('data-weight', '').attr('data-amount', '').removeData().html('');
	} else {
		fromSlot.find('.item-amount').text(newFromAmount);
		fromSlot.attr('data-amount', newFromAmount);
	}

	var existingToSlot = toSlot.parent().find(`.item-box[data-name="${itemName}"]`);
	if (existingToSlot.length) {
		var existingAmount = parseInt(existingToSlot.find('.item-amount').text()) || parseInt(existingToSlot.attr('data-amount')) || 0;
		var newAmount = existingAmount + amount;
		existingToSlot.find('.item-amount').text(newAmount);
		existingToSlot.attr('data-amount', newAmount);
	} else {
		let wor = (itemName || "").split("|");
		toSlot.html(`
			<img src="${IMAGE_URL}${itemImage(itemName)}.png" onerror="this.style.visibility='hidden'">
			<div class="item-amount">${amount}</div>
		`).attr('data-name', itemName).attr('data-label', itemLabel).attr('data-description', itemDesc).attr('data-amount', amount).attr('data-weight', itemWeight || 0).attr('data-chest', true);
		toSlot.draggable({ helper: dragHelper, appendTo: ".inventory", revert: 'invalid', containment: 'document' });
	}
}

async function openInventory(items, totalWeight, maxWeight, refresh, other, PlayerInfo, isInVehicle, hotbar) {
	// Refresh actualizeaza doar inventarul jucatorului. Pastram contextul
	// inventarului secundar, altfel gunshop-ul devine accidental un chest.
	if (!refresh) {
		currentType = other ? (other.isVehicle ? "trunk" : "chest") : "normal"
		currentIsShop = other ? (other.isShop || false) : false
	} else if (other) {
		currentType = other.isVehicle ? "trunk" : "chest"
		currentIsShop = other.isShop || false
	}
	if (PlayerInfo != null) currentPlayerInfo = PlayerInfo
	currentIsInVehicle = isInVehicle
	isOpen = true

	if (!refresh) $('.inventory').fadeIn(300);

	$("#perchezitioneaza").show();
	if (isInVehicle) {
		$('#cere-torpedou').show();
		$('#cere-portbagaj').hide();
	} else {
		$('#cere-torpedou').hide();
		$('#cere-portbagaj').show();
	}

	$('.col-left .item-grid').find('.item-box').remove()
	$("#player-kg").text(totalWeight + " / " + maxWeight + " KG");

	var chestProgressbar = (totalWeight / maxWeight) * 100
	if (chestProgressbar > 100) chestProgressbar = 100;
	updateWeightSegments('#player-weight-segments', chestProgressbar);

	if (!refresh) {
		$('.col-right .item-grid').find('.item-box').remove()
		for (i = 1; i < (other != undefined && other.isVehicle != true && Inventory.ChestSlots) + 1; i++) {
			$('.col-right .other-items').append(`<div data-other-slot="${i}" class="item-box"></div>`)
		}
		for (i = 1; i < (other != undefined && other.isVehicle && Inventory.MaxTrunkSlots) + 1; i++) {
			$('.col-right .other-items').append(`<div data-other-slot="${i}" class="item-box"></div>`)
		}
		if (other && other.inventory) {
			$('.col-center').hide();
			$('.col-right').show().attr('data-inventory', 'other');
			$("#other-kg").text((other.totalChestWeight || 0) + " / " + (other.maxChestWeight || 0) + " KG");
			var chestPct = ((other.totalChestWeight || 0) / (other.maxChestWeight || 1)) * 100;
			if (chestPct > 100) chestPct = 100;
			updateWeightSegments('#other-weight-segments', chestPct);
			$.each(other.inventory, function (k, v) {
				if (v != null) {
					let wor = (v.name || "").split("|");
					$('.col-right').find(`[data-other-slot="${v.slot || (k+1)}"]`).html(`
						<img src="${IMAGE_URL}${itemImage(v.name)}.png" onerror="this.style.visibility='hidden'">
						${currentIsShop ? `<div class="item-price">$${Number(v.price || 0).toLocaleString()}</div>` : `<div class="item-amount">${v.amount || v.count || 0}</div>`}
					`).attr('data-name', v.name).attr('data-label', v.label).attr('data-description', v.description).attr('data-amount', v.amount || v.count || 0).attr('data-weight', v.weight).attr('data-price', v.price || 0).attr('data-chest', true)
				}
			})
		} else {
			$('.col-center').show();
			$('.col-right').hide();
		}
	}

	for (i = 1; i < Inventory.MaxSlots + 13; i++) {
		$('.col-left .player-items').append(`<div data-slot="${i}" class="item-box"></div>`)
	}

	$.each(items, function (k, v) {
		if (v != null) {
			let wor = (v.name || "").split("|");
			$('.col-left').find(`[data-slot="${v.slot || (k+1)}"]`).html(`
				<img src="${IMAGE_URL}${itemImage(v.name)}.png" onerror="this.style.visibility='hidden'">
				<div class="item-amount">${v.amount || v.count || 0}</div>
			`).attr('data-name', v.name).attr('data-label', v.label).attr('data-description', v.description).attr('data-amount', v.amount || v.count || 0).attr('data-weight', v.weight)
		}
	})

	$('.item-grid .item-box').each(function () {
		if ($(this).data('name')) {
			$(this).draggable({
				helper: dragHelper,
				appendTo: ".inventory",
				revert: 'invalid',
				containment: 'document',
			})
		}
	})

	setupItemGridDroppable();

	$('.eq-slot').off().click(function () {
		$.post('https://' + GetParentResourceName() + '/ChangeVariation', JSON.stringify({
			component: $(this).attr('id')
		}))
	})

	populateHotbar(hotbar);

	$('.fast-row .item-box').each(function () {
		if ($(this).data('name')) {
			$(this).draggable({
				helper: dragHelper,
				appendTo: ".inventory",
				revert: 'invalid',
				containment: 'document',
			})
		}
	})

	updateItemAmountPositions();
}

function populateHotbar(hotbar) {
	$('.fast-row').find('.item-box').remove()
	for (let i = 1; i <= 5; i++) {
		$('.fast-row').append(`
			<div data-utilitati-slot="slot-${i}" class="item-box">
				<div class="item-hotbar-key">${i}</div>
			</div>
		`)
	}
	if (hotbar) {
		$.each(hotbar, function (k, v) {
			if (v && v.name) {
				let wor = v.name.split("|");
				let slotEl = $('.fast-row').find(`[data-utilitati-slot="${k}"]`);
				if (slotEl.length) {
					slotEl.html(`
						<img src="${IMAGE_URL}${itemImage(v.name)}.png" onerror="this.style.visibility='hidden'">
						<div class="item-hotbar-key">${k.replace('slot-', '')}</div>
					`).attr('data-name', v.name);
				}
			}
		})
	}
	setupHotbarDroppable();
}

function setupHotbarDroppable() {
	$(".fast-row .item-box").droppable({
		hoverClass: 'button-hover',
		drop: async function (event, ui) {
			var toContainer = $(this).closest('[data-inventory]');
			var fromContainer = ui.draggable.closest('[data-inventory]');
			if ($(this).data('name') == undefined) {
				var toinventory = toContainer.attr('data-inventory');
				var frominventory = fromContainer.attr('data-inventory');
				if (toinventory == 'quick' && frominventory == 'player') {
					let toSlot = $(this).attr('data-utilitati-slot');
					$.post('https://' + GetParentResourceName() + '/EquipItem', JSON.stringify({ tip: toSlot, name: ui.draggable.data('name') }))
				} else if (toinventory == 'player' && frominventory == 'quick') {
					let fromSlot = ui.draggable.attr('data-utilitati-slot');
					$.post('https://' + GetParentResourceName() + '/UnequipItem', JSON.stringify({ tip: fromSlot, name: ui.draggable.data('name') }))
				}
			}
		}
	});
}

function updateItemAmountPositions() {
	$(".item-amount").each(function () {
		var t = $(this).text().length;
		if (t >= 4) $(this).css({ fontSize: "9px" });
		else if (t == 3) $(this).css({ fontSize: "10px" });
		else if (t == 2) $(this).css({ fontSize: "11px" });
		else $(this).css({ fontSize: "12px" });
	});
}

function applyChestData(data) {
	if (!data) return
	currentIsShop = data.isShop || false
	$('.col-center').hide()
	$('.col-right').show()
	$('.col-right .item-grid').find('.item-box').remove()
	var chestItems = data.itemList || []
	var chestWeight = data.weight || 0
	var chestMaxWeight = data.maxWeight || 100
	$("#other-kg").text(chestWeight + " / " + chestMaxWeight + " KG")
	var chestPct = (chestWeight / chestMaxWeight) * 100
	if (chestPct > 100) chestPct = 100
	updateWeightSegments('#other-weight-segments', chestPct)
	var maxSlots = data.isVehicle ? Inventory.MaxTrunkSlots : (Inventory.ChestSlots || 42)
	for (i = 1; i < maxSlots + 1; i++) {
		$('.col-right .other-items').append(`<div data-other-slot="${i}" class="item-box"></div>`)
	}
	$.each(chestItems, function (k, v) {
		if (v != null) {
			let wor = (v.name || "").split("|")
			$('.col-right').find(`[data-other-slot="${(k+1)}"]`).html(`
				<img src="${IMAGE_URL}${itemImage(v.name)}.png" onerror="this.style.visibility='hidden'">
				${currentIsShop ? `<div class="item-price">$${Number(v.price || 0).toLocaleString()}</div>` : `<div class="item-amount">${v.count || 0}</div>`}
			`).attr('data-name', v.name).attr('data-label', v.label).attr('data-description', v.description).attr('data-amount', v.count || 0).attr('data-weight', v.weight || 0).attr('data-price', v.price || 0).attr('data-chest', true)
		}
	})
	$('.col-right .item-grid .item-box').each(function () {
		if ($(this).data('name')) {
			$(this).draggable({ helper: dragHelper, appendTo: ".inventory", revert: 'invalid', containment: 'document' })
		}
	})
	setupItemGridDroppable();
}

const closeInventory = () => {
	if (!isOpen) return;
	isOpen = false;
	pendingChestData = null;
	shopTransactionPending = false;
	$.post('https://' + GetParentResourceName() + '/CloseInventory')
	prompt_onclose();
	if (selectedItem) { selectedItem = false; $(".iteminfo-container").fadeOut(150); }
	$('.prompt-wrapper').removeClass('visible').css('display', 'none');
	$('#prompt-price').hide();
	$('#prompt-input').off('input');
	$('.inventory').fadeOut(300);
}

window.addEventListener('message', function (event) {
	switch (event.data.action) {
		case 'openInventory':
			isOpen = true
			openInventory(event.data.inventory, event.data.totalWeight, event.data.maxWeight, false, event.data.other, event.data.playerData, event.data.isInVehicle, event.data.hotbar)
			if (pendingChestData) { var d = pendingChestData; pendingChestData = null; applyChestData(d) }
			break;
		case 'setSecondInventory':
			if (!isOpen) { pendingChestData = event.data; return }
			applyChestData(event.data)
			break;
		case 'refresh':
			if (!isOpen) return;
			openInventory(event.data.inventory, event.data.totalWeight, event.data.maxWeight, true, event.data.other, event.data.playerData, event.data.isInVehicle, event.data.hotbar)
			break;
		case 'close':
			isOpen = false
			closeInventory();
			break;
	}
})

$(document).on('keydown', function (event) {
	if (event.keyCode == 27) closeInventory()
}).on("mousedown", ".item-grid .item-box, .fast-row .item-box", function (e) {
	e.preventDefault();
	if (e.which == 3) {
		if ($(this).data("label") != null && !$(this).data("chest")) {
			$(".iteminfo-container").fadeIn(150)
			openItemSelector($(this).data("name"), $(this).data("label"), $(this).data("description"), $(this).data("weight"), $(this).data("amount"), $(this));
		} else { selectedItem = false; $(".iteminfo-container").fadeOut(150); }
	} else if (e.which == 1) { if (selectedItem) selectedItem = false; $(".iteminfo-container").fadeOut(150); }
}).on("click", "#item-use", (e) => {
	e.preventDefault();
	if (selectedItem) $.post('https://' + GetParentResourceName() + '/UseItem', JSON.stringify({ item: selectedItem.item }));
	selectedItem = false;
	$(".iteminfo-container").fadeOut(150);
	closeInventory()
}).on("click", "#item-drop", async function (event) {
	event.preventDefault();
	if (!selectedItem) return;
	var amt = 1;
	if (selectedItem.amount > 1) {
		$(".iteminfo-container").fadeOut(150);
		let obj = await InventoryPrompt("CÂT ARUNCI?", selectedItem.amount);
		amt = parseInt(obj) || 0
	} else { $(".iteminfo-container").fadeOut(150); }
	if (amt > 0) {
		$.post('https://' + GetParentResourceName() + '/DropItem', JSON.stringify({ item: selectedItem.item, amount: amt, label: selectedItem.label }));
	}
	closeInventory()
	selectedItem = false;
}).on("click", "#item-give", async function (event) {
	event.preventDefault();
	if (!selectedItem) return;
	var amt = 1;
	if (selectedItem.amount > 1) {
		$(".iteminfo-container").fadeOut(150);
		let obj = await InventoryPrompt("CÂT OFERI?", selectedItem.amount);
		amt = parseInt(obj) || 0;
	} else { $(".iteminfo-container").fadeOut(150); }
	if (amt > 0) {
		$.post('https://' + GetParentResourceName() + '/GiveItem', JSON.stringify({ item: selectedItem.item, amount: amt }));
	}
	closeInventory()
	selectedItem = false;
}).on("click", '#ofera-bani', async function (event) {
	event.preventDefault();
	closeInventory()
	$.post('https://' + GetParentResourceName() + '/GiveMoney', JSON.stringify({}));
}).on("click", '#cere-portbagaj', async function (event) {
	event.preventDefault();
	$.post('https://' + GetParentResourceName() + '/CerePortbagaj', JSON.stringify({}));
}).on("click", '#cere-torpedou', async function (event) {
	event.preventDefault();
	$.post('https://' + GetParentResourceName() + '/CereTorpedou', JSON.stringify({}));
}).on("click", '#perchezitioneaza', async function (event) {
	event.preventDefault();
	$.post('https://' + GetParentResourceName() + '/Perchezitioneaza', JSON.stringify({}));
}).on("click", '.close-btn', async function (event) {
	event.preventDefault();
	closeInventory();
});
