$code = @"
using System;
using System.IO;

public class MusicGen {
    public static void Generate(string path, double durationSec) {
        int sampleRate = 44100;
        int totalSamples = (int)(durationSec * sampleRate);
        double bpm = 104.0;
        double beatSec = 60.0 / bpm;

        // Uplifting trustworthy corporate progression: Cmaj7 -> G -> Am7 -> Fmaj7
        double[][] chords = new double[][] {
            new double[] { 130.81, 261.63, 329.63, 392.00, 493.88 }, // Cmaj7
            new double[] { 98.00,  246.94, 293.66, 392.00, 493.88 }, // G
            new double[] { 110.00, 220.00, 261.63, 329.63, 392.00 }, // Am7
            new double[] { 87.31,  220.00, 261.63, 349.23, 440.00 }  // Fmaj7
        };

        // Gentle optimistic melody notes (pentatonic)
        double[] melody = new double[] {
            523.25, 659.25, 783.99, 659.25,
            587.33, 659.25, 783.99, 880.00,
            783.99, 659.25, 523.25, 587.33,
            659.25, 523.25, 440.00, 523.25
        };

        using (var fs = new FileStream(path, FileMode.Create))
        using (var bw = new BinaryWriter(fs)) {
            int dataBytes = totalSamples * 4; // 16-bit stereo
            bw.Write(System.Text.Encoding.ASCII.GetBytes("RIFF"));
            bw.Write(36 + dataBytes);
            bw.Write(System.Text.Encoding.ASCII.GetBytes("WAVE"));
            bw.Write(System.Text.Encoding.ASCII.GetBytes("fmt "));
            bw.Write(16);
            bw.Write((short)1);
            bw.Write((short)2);
            bw.Write(sampleRate);
            bw.Write(sampleRate * 4);
            bw.Write((short)4);
            bw.Write((short)16);
            bw.Write(System.Text.Encoding.ASCII.GetBytes("data"));
            bw.Write(dataBytes);

            Random rng = new Random(42);
            for (int i = 0; i < totalSamples; i++) {
                double t = (double)i / sampleRate;
                double beat = t / beatSec;
                int bar = ((int)(beat / 4.0)) % 4;
                double beatInBar = beat % 4.0;
                double eighth = (beat * 2.0) % 1.0;
                int melIdx = ((int)(beat * 2.0)) % melody.Length;

                double[] ch = chords[bar];

                // 1. Warm pad
                double pad = 0;
                for (int n = 0; n < ch.Length; n++) {
                    double f = ch[n];
                    pad += Math.Sin(2 * Math.PI * f * t) * (n == 0 ? 0.14 : 0.06);
                }

                // 2. Soft electric-piano / acoustic pluck on 8th notes
                double envPluck = Math.Exp(-eighth * 4.5);
                double mf = melody[melIdx];
                double pluck = (Math.Sin(2 * Math.PI * mf * t) * 0.7 +
                                Math.Sin(2 * Math.PI * mf * 2.0 * t) * 0.22 +
                                Math.Sin(2 * Math.PI * mf * 3.0 * t) * 0.08) * envPluck * 0.16;

                // 3. Gentle bass pulse on beats 0 and 2
                double bassBeat = beat % 2.0;
                double envBass = Math.Exp(-bassBeat * 3.2);
                double bass = Math.Sin(2 * Math.PI * ch[0] * t) * envBass * 0.22;

                // 4. Soft kick & shaker after intro (t >= 4.5s)
                double drums = 0;
                if (t >= 4.5) {
                    double kickT = (beat % 1.0) * beatSec;
                    if (kickT < 0.12) {
                        double kf = 95.0 * Math.Exp(-kickT * 28.0) + 42.0;
                        drums += Math.Sin(2 * Math.PI * kf * kickT) * Math.Exp(-kickT * 24.0) * 0.22;
                    }
                    double hatT = ((beat + 0.5) % 1.0) * beatSec;
                    if (hatT < 0.04) {
                        drums += (rng.NextDouble() * 2.0 - 1.0) * Math.Exp(-hatT * 90.0) * 0.035;
                    }
                }

                // Master envelope (fade in/out)
                double master = 1.0;
                if (t < 0.5) master = t / 0.5;
                if (t > durationSec - 1.6) master = Math.Max(0.0, (durationSec - t) / 1.6);

                double left = (pad + pluck * 0.9 + bass + drums) * master * 0.65;
                double right = (pad + pluck * 1.1 + bass + drums) * master * 0.65;

                short sL = (short)(Math.Max(-0.98, Math.Min(0.98, left)) * 32767);
                short sR = (short)(Math.Max(-0.98, Math.Min(0.98, right)) * 32767);
                bw.Write(sL);
                bw.Write(sR);
            }
        }
    }
}
"@
Add-Type -TypeDefinition $code
[MusicGen]::Generate("c:\Users\USER\Documents\asdasf\assets\music.wav", 28.0)
Get-Item "c:\Users\USER\Documents\asdasf\assets\music.wav" | Select-Object Name, Length
