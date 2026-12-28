function FindProxyForURL(url, host) {
	var LIST = [
		"SOCKS5 5.255.103.55:1080"
	];
	var PROXY = LIST.join("; ") + "; DIRECT";
	var DIRECT = "DIRECT";

	if (
		shExpMatch(host, "chatgpt.com") ||
		shExpMatch(host, "hidemy.name") ||
		shExpMatch(host, "ifconfig.io") ||
		shExpMatch(host, "inv.nadeko.net") ||
		shExpMatch(host, "*.linkedin.com") ||
		shExpMatch(host, "meet.google.com") ||
		shExpMatch(host, "*.proton.me") ||
		shExpMatch(host, "rutracker.*")
	) {
		return PROXY;
	}
	return DIRECT;
}
