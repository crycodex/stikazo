/*
 * Copyright (c) WhatsApp Inc. and its affiliates.
 * All rights reserved.
 *
 * This source code is licensed under the BSD-style license found in the
 * LICENSE file in the root directory of this source tree.
 */

package com.liatofer.whatsapp_stickers_injector;

import android.os.Parcel;
import android.os.Parcelable;

import java.util.List;

class Sticker implements Parcelable {
    final String imageFileName;
    final List<String> emojis;
    /** Optional. Short alias WhatsApp requests for the sound (e.g. sound_0.opus), or null. */
    final String soundFileName;
    /** Optional. Encoded real path of the sound file (same _MZN_FD_ scheme as images), or null. */
    final String soundPath;
    long size;

    Sticker(String imageFileName, List<String> emojis) {
        this(imageFileName, emojis, null, null);
    }

    Sticker(String imageFileName, List<String> emojis, String soundFileName, String soundPath) {
        this.imageFileName = imageFileName;
        this.emojis = emojis;
        boolean hasSound = soundFileName != null && !soundFileName.isEmpty()
                && soundPath != null && !soundPath.isEmpty();
        this.soundFileName = hasSound ? soundFileName : null;
        this.soundPath = hasSound ? soundPath : null;
    }

    boolean hasSound() {
        return soundFileName != null;
    }

    private Sticker(Parcel in) {
        imageFileName = in.readString();
        emojis = in.createStringArrayList();
        soundFileName = in.readString();
        soundPath = in.readString();
        size = in.readLong();
    }

    public static final Creator<Sticker> CREATOR = new Creator<Sticker>() {
        @Override
        public Sticker createFromParcel(Parcel in) {
            return new Sticker(in);
        }

        @Override
        public Sticker[] newArray(int size) {
            return new Sticker[size];
        }
    };

    public void setSize(long size) {
        this.size = size;
    }

    @Override
    public int describeContents() {
        return 0;
    }

    @Override
    public void writeToParcel(Parcel dest, int flags) {
        dest.writeString(imageFileName);
        dest.writeStringList(emojis);
        dest.writeString(soundFileName);
        dest.writeString(soundPath);
        dest.writeLong(size);
    }
}