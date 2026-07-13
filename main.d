/+
 + Copyright (c) 2026 Brian Callahan <bcallaha@monmouth.edu>
 +
 + Permission to use, copy, modify, and distribute this software for any
 + purpose with or without fee is hereby granted, provided that the above
 + copyright notice and this permission notice appear in all copies.
 +
 + THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
 + WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
 + MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
 + ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
 + WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
 + ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
 + OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
 +/

import std.file;
import std.process;
import std.stdio;
import std.string;

import gdc.config;

int main(string[] args) {
    string[] av;
    bool first = true, mf, mt, oflag;

    foreach (arg; args) {
        if (first) {
            first = false;
            av ~= dmd();
            continue;
        }

        if (oflag) {
            oflag = false;
            av ~= "-of" ~ arg;
            continue;
        }

        if (mf) {
            mf = false;
            try {
                std.file.write(arg, "\n");
            } catch (FileException e) {
                stderr.writeln("gdc: error: could not create file " ~ arg ~ ": " ~ e.msg);
            }
            continue;
        }

        if (mt) {
            mt = false;
            continue;
        }

        if (arg.startsWith("-O")) {
            av ~= "-O";
            continue;
        }

        if (arg.startsWith("-W"))
            continue;

        if (arg.startsWith("-M")) {
            switch (arg) {
            case "-MF":
                mf = true;
                break;
            case "-MT":
                mt = true;
                break;
            default:
                break;
            }
            continue;
        }

        if (arg.startsWith("-L")) {
            av ~= "-L=" ~ arg;
            continue;
        }

        if (arg.startsWith("-l")) {
            av ~= "-L=" ~ arg;
            continue;
        }

        if (arg.startsWith("-D")) {
            av ~= "-P=" ~ arg;
            continue;
        }

        if (arg.startsWith("-fversion=")) {
            av ~= "-" ~ arg[2 ..$];
            continue;
        }

        switch (arg) {
        case "-fPIC":
        case "-fPIE":
        case "-fasynchronous-unwind-tables":
        case "-fno-PIE":
        case "-fno-exceptions":
        case "-fno-rtti":
        case "-fno-strict-aliasing":
        case "-frelease":
        case "-pedantic":
        case "-pipe":
        case "-static-libgcc":
        case "-static-libphobos":
        case "-static-libstdc++":
            break;
        case "-finline":
            av ~= "-inline";
            break;
        case "-o":
            oflag = true;
            break;
        case "-no-pie":
        case "-nopie":
        case "-rdynamic":
            av ~= "-Xcc=" ~ arg;
            break;
        default:
            av ~= arg;
        }
    }

    return av.spawnProcess.wait;
}
