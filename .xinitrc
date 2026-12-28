#!/bin/sh

if [[ -x "$(whence -p dbus-launch)" && -z "$DBUS_SESSION_BUS_ADDRESS" ]]; then
	eval $(dbus-launch --sh-syntax --exit-with-x11)
fi

if [ -d ~/.local/share/fonts ]; then
	xset +fp ~/.local/share/fonts
fi

if [ -f ~/.Xresources ]; then
	xrdb -merge ~/.Xresources
fi

if [ -f ~/.Xmodmap ]; then
	xmodmap ~/.Xmodmap
fi

xsetroot -cursor_name right_ptr -solid '#262626'
xset m 1/1 1

if [ "$UGEN" ]; then
	usbconfig -d "$UGEN" power_on
fi

exec bspwm
