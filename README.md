# Filtering Out Satellite Signals

ECE 313 (Linear Systems and Signals) Mini-Project #2, The University of Texas at Austin, Fall 2026

Team: Devansh Joshi, Mayank Konduri, Luka Vukmirica

## Overview

For this project we were given one audio file, `mystery_satelliteSignal.wav`, that simulates what a phone would pick up if three satellites were sending it signals at the same time (like a satellite direct-to-cell downlink). Each satellite took a short piece of classical music and modulated it onto its own carrier frequency. All three got added together along with some noise, and the result was sampled at 48 kHz.

Our job was to pull the three songs back apart, bring each one back down to baseband, clean it up, and then figure out which piece of music each satellite was actually sending. Everything was done in MATLAB, and we wrote up the full analysis as an IEEE style report.

![Transmit and receive block diagram](images/block_diagram.png)

## The Assignment

The project was split into two main parts:

1. **Filtering out unwanted signals and noise.** Find the carrier frequency of each satellite signal, derive an FIR nulling filter, and cascade nulling filters so that only one satellite's signal is left at a time.
2. **Demodulating the bandpass signal.** Multiply each isolated signal by its carrier to shift it down to 0 Hz, then lowpass filter it to get rid of the extra copies that demodulation creates. After that, listen to the result and match it to one of the reference pieces.

On top of that we had to compare different filter implementations (our nulling filters vs MATLAB's `designfilt` and `lowpass()`) by number of coefficients, runtime, and frequency response.

## Finding the Signals

Looking at the spectrum of the mystery signal, there are three clear band pairs centered at plus/minus 7630 Hz, 15000 Hz, and 19911 Hz. The space in between has a noise floor of around 10 to 30 in magnitude.

![Spectrum of the mystery signal](images/mystery_signal_spectrum.png)

| Satellite | Carrier (Hz) | Lower edge (Hz) | Upper edge (Hz) | Bandwidth (Hz) |
|---|---|---|---|---|
| Song 1 (AST) | 7630 | 6250.6 | 9009.0 | 2758.4 |
| Song 2 (AmazonLEO) | 15000 | 12794.8 | 17118.6 | 4323.8 |
| Song 3 (Starlink) | 19911 | 17949.8 | 21873.2 | 3923.4 |

## Nulling Filter Design

To remove a frequency f0, the filter's transfer function needs zeros on the unit circle at e^(jw0) and e^(-jw0), where w0 = 2*pi*f0/fs. Multiplying those two factors out gives

```
H(z) = C (1 - 2cos(w0) z^-1 + z^-2)
h[n] = C {1, -2cos(w0), 1}
```

where C = 1/(2 - 2cos(w0)) sets the gain at DC to 1 so the filter doesn't scale the signal we want to keep. The full derivation is in Appendix A of the report, and the MATLAB version is the `compute_coeffs_nullingFIR` function at the bottom of the main script.

To isolate one song, we cascade nulling filters for the other two carriers. Since cascading LTI systems is just convolving their impulse responses, the final filter coefficients come from `conv`-ing the individual filters together.

![Cascade of two LTI nulling filters](images/cascaded_lti.png)

### 2-null vs 6-null

A 2-null filter (one null per unwanted carrier) worked fine for Song 1. Its peak was about 745 and the leftover bands from the other songs were around 17, so roughly 44x stronger.

Songs 2 and 3 were a different story. With only 2 nulls, Song 2 was only about 11x stronger than the leftovers and Song 3 was about 22x. The problem is that one null only kills a narrow slice of frequencies, but each song is a few kHz wide. The leftover peaks sat pretty symmetrically around the unwanted carriers (about plus/minus 589 Hz), so we added extra nulls at those sidebands:

- Song 2: nulls at 7630, 7041, 8219, 19911, 19323, 20499 Hz
- Song 3: nulls at 7630, 7041, 8219, 15000, 14650, 15350 Hz

With 6 nulls the unwanted bands dropped below about -65 dB and weren't visible in the spectrum anymore.

![Song 2 final 6-null filter response](images/song2_6null_filter_response.png)

![Song 2 after the 6-null filter](images/song2_after_6null.png)

The hump near 0 Hz in Song 2 comes from the low frequency gain of the filter. We figured demodulation would push it up to a higher frequency where the lowpass filter would remove it, and that ended up being the case.

## Demodulation

Each isolated signal is roughly w[n] = m[n] cos(2*pi*fc*n/fs). Multiplying by the same carrier again and using cos^2(x) = 1/2 + cos(2x)/2 gives

```
v[n] = (1/2) m[n] + (1/2) m[n] cos(2*pi*(2fc)*n/fs)
```

so we get the song back at baseband plus a copy at 2fc.

![Song 1 after demodulation](images/song1_demodulated.png)

For Song 1, 2fc = 15260 Hz, which is under fs/2 = 24 kHz, so the extra copy shows up right where you'd expect. For Songs 2 and 3, 2fc is 30000 Hz and 39822 Hz, both above 24 kHz, so they alias down to plus/minus 18000 Hz and plus/minus 8178 Hz. Both of those were still far enough from the baseband copy (which only spans about plus/minus 5 kHz) that the lowpass filter could handle them.

## Lowpass Filtering

We used one lowpass filter for all three songs since all of them sit below about 2400 Hz once they're at baseband. We tried two ways of building it:

- **`designfilt`:** passband edge at 2400 Hz, stopband edge at 3000 Hz, 100 dB of stopband attenuation. This gave a very sharp cutoff.
- **`lowpass()`:** cutoff at 2400 Hz. Easier to call but less control, and the roll-off is more gradual so a bit more of the edge frequencies get through.

![designfilt lowpass filter response](images/designfilt_lowpass_response.png)

After filtering we scaled each signal by 2 to undo the 1/2 from the cosine identity. The only thing left in each spectrum is the band at 0 Hz.

![Final recovered songs](images/final_recovered_songs.png)

### Comparing the filters

| Filter | Coefficients | Runtime (ms) |
|---|---|---|
| 2-null | 5 | 0.58 |
| 6-null | 13 | 0.67 |
| `designfilt` | 256 | 0.82 |
| `lowpass()` | 53 | 125 |

Cascading N single null filters gives 2N + 1 coefficients, which is why the 2-null and 6-null filters are so short. Even with 256 coefficients, `designfilt` ran in about the same time as the nulling filters. `lowpass()` was around 150x slower because it designs the filter every time you call it. We ended up going with `designfilt` for the final outputs.

## Results

We matched the songs by ear after demodulation:

| Satellite | Piece |
|---|---|
| Song 1 (AST) | The Entertainer, Scott Joplin |
| Song 2 (AmazonLEO) | Nocturne Op. 9 No. 2, Frederic Chopin |
| Song 3 (Starlink) | Swan Lake Op. 20 Act 2 No. 10, Pyotr Tchaikovsky |

The recovered audio is in the `audio/` folder if you want to listen to it. The original mystery signal just sounds like a bunch of high pitched noise, so the difference is pretty obvious.

## Repository Layout

```
src/
  miniProj2_demod_STARTER.m     main script (filtering, demodulation, lowpass, timing)
  plot_freqDomainAnalysis.m     spectrum + spectrogram helper (provided by the course)
  plot_timeDomainAnalysis.m     time domain plot helper (provided by the course)
audio/
  mystery_satelliteSignal.wav   the input signal we were given
  song1_prediction_Joplin.wav
  song2_prediction_Chopin.wav
  song3_prediction_Tchaikovsky.wav
report/
  ECE313_MiniProject2_Final_Report.pdf    full write-up with derivations and appendices
  MATLAB_Published_Output.pdf             published MATLAB run with every figure
images/                         figures used in this README
```

The main script kept the `_STARTER` name from the template we were given, but it's the finished code.

## Running It

1. Open MATLAB (we used it with the Signal Processing Toolbox, which you need for `designfilt`, `lowpass`, and `freqz`).
2. Copy `audio/mystery_satelliteSignal.wav` into `src/`, or add the `audio` folder to your path.
3. Run `src/miniProj2_demod_STARTER.m`.

The script plays the audio at each stage with `sound()`, so turn your volume down a little first. It also opens a lot of figures, and it writes the three recovered songs as .wav files at the end.

## Report

The full report is [here](report/ECE313_MiniProject2_Final_Report.pdf). It goes into a lot more detail on everything above, including the full nulling filter derivation, every frequency response and spectrum we looked at, and the MATLAB code in the appendices.

## Skills

- MATLAB for signal processing (`conv`, `freqz`, `fft`, `spectrogram`, `designfilt`, `lowpass`, `audioread`/`audiowrite`)
- FIR filter design from pole/zero placement and the z-transform
- Cascading LTI systems through convolution
- Frequency domain analysis with the FFT and spectrograms
- Amplitude modulation and demodulation
- Sampling and aliasing (Nyquist limit)
- Comparing filter designs by length, runtime, and frequency response
- Technical writing in IEEE format
- Working on a team of three

## Acknowledgments

The project assignment, the mystery signal, and the plotting helper functions were provided by Dr. Brian Evans and TA Ms. Alice Liu.

Built as part of ECE 313 at UT Austin.
