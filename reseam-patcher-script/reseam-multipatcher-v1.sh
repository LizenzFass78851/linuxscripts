#!/bin/bash

# script.sh f
forced=${1:-n}
forcemark=""

if [ "$forced" = "f" ]; then
	forcemark="--ignore-versions"
fi

# youtube
YOUTUBEAPKS="$(ls ./com.google.android.youtube*.apk)"

## patch apk
for YOUTUBEAPK in ${YOUTUBEAPKS}; do
	echo patch $YOUTUBEAPK
	PATCH_BUNDLE="$(ls -1 ./*rvx*patches.reseam 2>/dev/null | head -n 1)"
	if [ -z "$PATCH_BUNDLE" ]; then
		PATCH_BUNDLE="$(ls -1 ./reseam-patches.reseam 2>/dev/null | head -n 1)"
	fi
	if [ -z "$PATCH_BUNDLE" ]; then
		PATCH_BUNDLE="$(ls -1 ./*patches.reseam 2>/dev/null | head -n 1)"
	fi
	if echo "$PATCH_BUNDLE" | grep -qi rvx; then
		PATCH_BUNDLE_KIND="rvx"
		PATCH_TRUST_ARG="--trust db2e5a51daef4effaae1e8bf487aa7483e56f706f2428f123174f0dea663241e"
	else
		PATCH_BUNDLE_KIND="original"
		PATCH_TRUST_ARG="--trust 556c1b22f4e03398212ba10fe6a31db252df49f599b938d24a9f2b6baec41a1d"
	fi

	if [ "$PATCH_BUNDLE_KIND" = "rvx" ]; then
		$(ls ./reseam-linux-x64) patch \
		    --bundle "$PATCH_BUNDLE" \
		    $PATCH_TRUST_ARG \
		    $forcemark \
		    --disable "Swipe controls" \
		    --disable "Disable playlist autoplay" \
		    --disable "Downloads" \
		    --enable "Custom branding for YouTube" \
		    --option "rvx-patches/app.morphe.patches.youtube.layout.branding.customBrandingPatch.appIcon=afn_blue" \
		    --output $(echo $YOUTUBEAPK)_youtube_reseam.apk \
		    "$YOUTUBEAPK"
	else
		$(ls ./reseam-linux-x64) patch \
		    --bundle "$PATCH_BUNDLE" \
		    $PATCH_TRUST_ARG \
		    $forcemark \
		    --leave-out-failed \
		    --disable "Swipe controls" \
		    --disable "Alternative thumbnails" \
		    --disable "Downloads" \
		    --output $(echo $YOUTUBEAPK)_youtube_reseam.apk \
		    "$YOUTUBEAPK"
	fi


	## sign apk
	echo sign $YOUTUBEAPK
	java \
	    -jar apksigner.jar sign \
	    --ks "reseam-self-build.keystore" \
	    --ks-pass pass:$(cat ./reseam-self-build.password.txt) \
	    --out "$(echo $YOUTUBEAPK)_youtube_reseam_signed.apk" \
	    "$(echo $YOUTUBEAPK)_youtube_reseam.apk"
done
