%% housekeeping workspace
clear all; close all; clc;
dbstop error;

%% (0) Load mystery signal
fileName = "mystery_satelliteSignal.wav";
[mystSig,fsm] = audioread(fileName);

sound(mystSig, fsm);
pause(6);

% RECOMMENDED: Analyze mystery signal through frequency domain.
plot_freqDomainAnalysis(mystSig,fsm,'Satellite Signal');

%% (1) Filtering
% ------------- 2.0 Filtering Out Unwanted Signals and Noise --------------

% Our mysterySignal contains multiple signals. We must isolate each signal
% individually by filtering out unwanted signals and noise at undesired
% frequencies. This can be implemented through a cascade of simple one-zero
% filters.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% For EACH identified "satellite" signal... %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

song1 = 7630; % Signal 1 at 7630 Hz (we need to isolate these sequentially)
song2 = 15000; % Signal 2 at 15000 Hz (we need to isolate these sequentially)
song3 = 19911; % Signal 3 at 19911 Hz (we need to isolate these sequentially)

filt1coef = compute_coeffs_nullingFIR(song1,fsm); % coefficients to null 'song1'
filt2coef = compute_coeffs_nullingFIR(song2,fsm); % coefficients to null 'song2'
filt3coef = compute_coeffs_nullingFIR(song3,fsm); % coefficients to null 'song3'

% -------------- Apply the Nulling Filter to the mystery signal. --------------
removed_song1 = conv(mystSig, filt1coef,  'same');

% sub-task #1 - Isolating Song 1
removed_song2_from_song1 = conv(mystSig, filt2coef,  'same'); % convolution increases sample size, so by using 'same,' we keep the size the same.
isolated_song1 = conv(removed_song2_from_song1, filt3coef, 'same');

% sub-task #2 - Isolating Song 2
isolated_song2 = conv(removed_song1, filt3coef, 'same');

% sub-task #3 - Isolating Song 3
isolated_song3 = conv(removed_song1, filt2coef, 'same');

% -------------- Analyze the designed Nulling Filter's frequency response. --------------
final_song1_filter = conv(filt2coef,filt3coef); % total coefficients, and 'same' not needed, as applied on cascading system
final_song2_filter = conv(filt1coef,filt3coef);
final_song3_filter = conv(filt1coef,filt2coef);

figure;
freqz(final_song1_filter, 1, 8192, fsm); % Frequency-Domain Response for Aggregate LTI System to isolate Song 1.
sgtitle('Song 1 (AST, 7630 Hz): 2-Frequencies Nulled Cascaded Filter Response');

figure;
freqz(final_song2_filter, 1, 8192, fsm); % Frequency-Domain Response for Aggregate LTI System to isolate Song 2.
sgtitle('Song 2 (AmazonLEO, 15000 Hz): 2-Frequencies Nulled Cascaded Filter Response');

figure;
freqz(final_song3_filter, 1, 8192, fsm); % Frequency-Domain Response for Aggregate LTI System to isolate Song 3.
sgtitle('Song 3 (Starlink, 19911 Hz): 2-Frequencies Nulled Cascaded Filter Response');

%  -------------- Determine if the filtered signal has removed enough frequency
%  components. Students may find it helpful to perform frequency
%  domain analysis to determine if the filtered output is "good
%  enough". --------------

plot_freqDomainAnalysis(isolated_song1,fsm,'Song 1 (isolated)');
plot_freqDomainAnalysis(isolated_song2,fsm,'Song 2 (isolated)');
plot_freqDomainAnalysis(isolated_song3,fsm,'Song 3 (isolated)');

% After analyzing the "Frequency Domain Representations" of all of the
% isolated songs, we have decided the following:

% Song 1: Has a peak magnitude of around 745 around the carrier frequency
% (7630 HZ). Its largest leftover has a magnitude around 17, meaning around
% 44x weaker, so we determined no additional null filter is needed.

% Song 2: Has a peak magnitude of around 1300 around the carrier frequency
% (15000 HZ). Its largest leftover has a magnitude around 123, meaning around
% 11x weaker, so we determined that an additional null filter is needed, as 
% the original filter has not 'nulled' as much as we have expected.

% Song 3: Has a peak magnitude of around 2842 around the carrier frequency
% (19911 HZ). Its largest leftover has a magnitude around 130, meaning around
% 22x weaker, so we determined that an additional null filter is needed, as 
% the original filter has not 'nulled' as much as we have expected.

%   -------------- Continue to design & apply Nulling Filters to the signal (this is
%   cascading filters together) until the final filtered signal
%   contains only the desired individual satellite components. (At
%   least 1 cascaded filter is necessary.) --------------

% Song 2 Filter Final Design
song2_null_frequencies = [song1, 7041, 8219, song3, 19323, 20499];
             % Format:    Song1, low, high, Song3, low,   high

initial_signal_tobeisolated_song2 = mystSig; % initial given signal
cascaded_song2_filtering_coeffs = 1; % storage for final cascaded LTI system coefficients
for null_freq = song2_null_frequencies % loop through all frequencies we need to null
    temp_coeffs = compute_coeffs_nullingFIR(null_freq, fsm); % coefficients to null a specific frequency
    cascaded_song2_filtering_coeffs = conv(cascaded_song2_filtering_coeffs, temp_coeffs); % building towards a final cascaded LTI system
end

figure;
freqz(cascaded_song2_filtering_coeffs, 1, 8192, fsm); % FINAL Frequency-Domain Response for Cascaded LTI System to isolate Song 2.
sgtitle('Song 2 (AmazonLEO, 15000 Hz): Final 6 Frequencies-Nulled Cascaded Filter Response');
initial_signal_tobeisolated_song2 = conv(initial_signal_tobeisolated_song2, cascaded_song2_filtering_coeffs, 'same'); % song2, completely isolated from the other song signals


% Song 3 Filter Final Design
song3_null_frequencies = [song1, 7041, 8219, song2, 14650, 15350];
             % Format:    Song1, low, high, Song2, low,   high

initial_signal_tobeisolated_song3 = mystSig; % initial given signal
cascaded_song3_filtering_coeffs = 1; % storage for final cascaded LTI system coefficients
for null_freq = song3_null_frequencies % loop through all frequencies we need to null
    temp_coeffs = compute_coeffs_nullingFIR(null_freq, fsm); % coefficients to null a specific frequency
    cascaded_song3_filtering_coeffs = conv(cascaded_song3_filtering_coeffs, temp_coeffs); % building towards a final cascaded LTI system
end

figure;
freqz(cascaded_song3_filtering_coeffs, 1, 8192, fsm); % FINAL Frequency-Domain Response for Cascaded LTI System to isolate Song 3.
sgtitle('Song 3 (Starlink, 19911 Hz): Final 6 Frequencies-Nulled Cascaded Filter Response');
initial_signal_tobeisolated_song3 = conv(initial_signal_tobeisolated_song3, cascaded_song3_filtering_coeffs, 'same'); % song3, completely isolated from the other song signals


% Re-filtering Results:
plot_freqDomainAnalysis(isolated_song1,fsm,'Song 1 (isolated)');
plot_freqDomainAnalysis(initial_signal_tobeisolated_song2,fsm,'Song 2 (isolated)'); % at this stage, we should have a (fully) isolated song2
plot_freqDomainAnalysis(initial_signal_tobeisolated_song3,fsm,'Song 3 (isolated)'); % at this stage, we should have a (fully) isolated song3

% Song 2: There is no leftover magnitude from AST/Starlink, so the song is
% significantly stronger than the remaning songs (not quantizable). There
% appears to be a hump near 0 Hz as a byproduct of the filter's low
% frequency gain; however, we have determined that demodulation will shift
% this component to around 10-20 kHz, so the final lowpass filter will
% remove it.

% Song 3: There is no leftover magnitude from AST/AmazonLeo, so the song is
% significantly stronger than the remaning songs (not quantizable). There
% does appear to be some noise generated near +/- 24kHz, but with a peak
% of around 131, compared to the song's peak of 3621 (28x weaker), so we
% decide to leave it, as it does not related to the other 2 signals.

%% (2) Demodulation
% ----------------------- 3.1 Modulation ----------------------------------

% Demodulation is necessary to bring signals back down to baseband
% (centered around 0 Hz). Demodulation can be performed by modulation
% followed by lowpass filtering. Modulation multiplies the bandpass
% signal by a sinusoid at the carrier frequency.

% Quick Prerequisite (generating 't' to plot over):
Ts = 1/fsm;
N = length(mystSig); % how many samples mystSig lasts for
tmax = (N-1) .* Ts;
t = (0 : Ts : tmax)';

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Modulation. For EACH identified "satellite" signal... %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Math behind the motivation of demodulation:
% cos^2(2*pi*fc*t) = 1/2 + cos(2*pi*(2fc)*t)/2
% m(t)*cos(2*pi*fc*t)*cos(2*pi*fc*t) = m(t)/2 + m(t)*cos(2*pi*(2fc)*t)/2

% -------------- Generate carrier sinusoid signals for the "satellite" signal --------------
carrier_sinusoid_song1 = cos(2*pi*song1*t);
carrier_sinusoid_song2 = cos(2*pi*song2*t);
carrier_sinusoid_song3 = cos(2*pi*song3*t);

% -------------- Demodulate the "satellite" signal with its corresponding carrier sinusoid --------------
demodulated_song1 = isolated_song1 .* carrier_sinusoid_song1;
demodulated_song2 = initial_signal_tobeisolated_song2 .* carrier_sinusoid_song2;
demodulated_song3 = initial_signal_tobeisolated_song3 .* carrier_sinusoid_song3;

% -------------- Analyze the demodulated signal --------------
plot_freqDomainAnalysis(demodulated_song1, fsm, 'Song 1 (demodulated ONLY)');
plot_freqDomainAnalysis(demodulated_song2, fsm, 'Song 2 (demodulated ONLY)');
plot_freqDomainAnalysis(demodulated_song3, fsm, 'Song 3 (demodulated ONLY)');

% Results from analyzing the three demodulated signals
% Song 1: Demodulating the filtered signal resulted in a copy of the signal
% centered around 0 Hz, and a second copy around +/- 15260 Hz,
% which is approximately twice the carrier frequency, matching the
% theoretical value from the cosine equation.

% Song 2: Demodulating the filtered signal resulted in a copy of the signal
% centered around 0 Hz and a second copy around +/- 30000 Hz,
% which is approximately twice the carrier frequency, but that exceeds fs/2, meaning we cannot
% capture that frequency and it will alias down to 2*pi(30000/48000 - 1) = -0.75 pi.
% This is also equivalent to an f0 of +/- 18000 Hz if converted back to
% continuous time. This is accurate to what is shown in the graph.

% Song 3: Demodulating the filtered signal resulted in a copy of the signal
% centered around 0 Hz and a second copy around +/- 39822 Hz,
% which is approximately twice the carrier frequency, but that exceeds fs/2, meaning we cannot
% capture that frequency and it will alias down to 2*pi(39822/48000 - 1) = -0.3408 pi.
% This is also equivalent to an f0 of +/- 8178 Hz if converted back to
% continuous time. This is accurate to what is shown in the graph.

% -------------- Playback individual signal audio for comparison --------------

sound(demodulated_song1, fsm); % Song 1
pause(tmax + 1);

% Song matching: The Entertainer (1902), by Scott Joplin. We are most
% confident of this answer because of the beats/notes matching almost
% perfectly. The only difference is that the actual youtube clip is must
% faster than the audio playback of the demodulated signal.

sound(demodulated_song2, fsm); % Song 2
pause(tmax + 1);  

% Song matching: Nocturnes, Op. 9 No. 2 (1832), by Frederich Chopin. We are
% also very confident about this choice, it is just that the actual youtube
% clip has a longer pause, but is faster, and our demodulate signal has no
% pause in the middle and is a bit slower. However, the notes match up, and
% we are confident in our choice.

sound(demodulated_song3, fsm); % Song 3
pause(tmax + 1);    

% Song matching: Swan Lake Op. 20 Act 2 No. 10 (1876), by Pytor
% Tchaikovsky. Last but not least, we chose this piece after comparing both
% sounds. We believe the notes match up, and we didn't rely on process of
% elimination, and this was actually the first piece we compared, so we are
% very confident that the demodulated signal is this piece of music.

% ----------------------- 3.2 Lowpass Filtering ---------------------------

% Filtering. Demodulation introduces additional copies of the "satellite"
% signal. We must filter out the additional copies in order to keep only
% the baseband components.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% For EACH identified "satellite" signal... %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   -------------- Filter out duplicate/aliased copies resulting from 
%   demodulation. For this filtering step, students are encouraged to try
%   available MATLAB filtering functions, and compare against their filter
%   implementations in Section (2) --------------

% (a) Using designfilt to obtain FIR filter coefficients

% We will use a common (one-for-all) lowpass filter as all our signals are centered below
% ~2400 Hz, so all frequencies above this benchmark can be attenuated.
common_lowpass_filter = designfilt('lowpassfir', ...
                                   'PassbandFrequency', 2400, ... 
                                   'StopbandFrequency', 3000, ...
                                   'StopbandAttenuation', 100, ...
                                   'SampleRate', fsm);

% Therefore, 'common_lowpass_filter' characterizes an FIR filter such that,
% whenever applied, passes frequency components below 2400 Hz essentially
% unchanged, and attenuates those above 3000 Hz by 100 db, meaning
% approximately 100,000x smaller in amplitude.

song1_fully_filtered = conv(demodulated_song1, common_lowpass_filter.Coefficients, 'same');
song1_final = 2 .* song1_fully_filtered; % song1 after lowpass filtering and scaling to adjust for cosine identity.

song2_fully_filtered = conv(demodulated_song2, common_lowpass_filter.Coefficients, 'same');
song2_final = 2 .* song2_fully_filtered; % song2 after lowpass filtering and scaling to adjust for cosine identity.

song3_fully_filtered = conv(demodulated_song3, common_lowpass_filter.Coefficients, 'same');
song3_final = 2 .* song3_fully_filtered; % song3 after lowpass filtering and scaling to adjust for cosine identity.

% (b) Utilizing MATLAB lowpass/bandpass/highpass filters

song1_low_pass_filtered = lowpass(demodulated_song1, 2400, fsm);
song1_lp_final = 2 .* song1_low_pass_filtered;

song2_low_pass_filtered = lowpass(demodulated_song2, 2400, fsm);
song2_lp_final = 2 .* song2_low_pass_filtered;

song3_low_pass_filtered = lowpass(demodulated_song3, 2400, fsm);
song3_lp_final = 2 .* song3_low_pass_filtered;

% -------------- Filter & signal analysis via frequency responses, spectrograms, etc --------------

% (a) v1: Using designfilt
figure;
freqz(common_lowpass_filter.Coefficients, 1, 8192, fsm); % To analyze the frequency-response of the customized lowpass filter 
sgtitle('(a) designfilt Customized Lowpass Filter Response');

plot_freqDomainAnalysis(song1_final, fsm, 'Song 1 (Received Signal), via designfilt'); % To analyze the final, isolated, song1
plot_freqDomainAnalysis(song2_final, fsm, 'Song 2 (Received Signal), via designfilt'); % To analyze the final, isolated, song2
plot_freqDomainAnalysis(song3_final, fsm, 'Song 3 (Received Signal), via designfilt'); % To analyze the final, isolated, song3

% (b) v2: Using MATLAB lowpass/bandpass/highpass filters
% we don't have actually coefficients returned, but we do know that
% MATLAB's lowpass() filter doesn't rely on the signal, and derives
% coefficients internally. Therefore, we can run the LPF again, and extract
% the coefficients.

[lpf_signal, lpf_object] = lowpass(demodulated_song1, 2400, fsm); % although we didn't need to re-filter song1 again, we did so just to get the general coefficients for lpf with 2400 Hz.
figure;
freqz(lpf_object.Coefficients, 1, 8192, fsm);
sgtitle('(b) MATLAB lowpass Filter Response');

plot_freqDomainAnalysis(song1_lp_final, fsm, 'Song 1 (Received Signal), via lowpass');
plot_freqDomainAnalysis(song2_lp_final, fsm, 'Song 2 (Received Signal), via lowpass');
plot_freqDomainAnalysis(song3_lp_final, fsm, 'Song 3 (Received Signal), via lowpass');

% -------------- Playback individual signal audio for comparison--------------

% NOTE: We only play 'designfilt' to avoid complicated comparison
sound(song1_final, fsm); % final Song 1 (Joplin, The Entertainer)
pause(tmax + 1);

sound(song2_final, fsm); % final Song 2 (Chopin, Nocturne Op. 9 No. 2)
pause(tmax + 1);

sound(song3_final, fsm); % final Song 3 (Tchaikovsky, Swan Lake)
pause(tmax + 1);

% -------------- Save final signals as audio files and include in submission --------------

% saving received Song1 as .wav File
output_fileName = 'song1_prediction_Joplin.wav';
audiowrite(output_fileName, song1_final, fsm);

% saving received Song2 as .wav File
output_fileName = 'song2_prediction_Chopin.wav';
audiowrite(output_fileName, song2_final, fsm);

% saving received Song3 as .wav File
output_fileName = 'song3_prediction_Tchaikovsky.wav';
audiowrite(output_fileName, song3_final, fsm);

% --------------- EXTRA CODE PRODUCED ONLY FOR REPORT PURPOSES ------------

% -------------- Filter coefficient lengths (3.2(b)(i)(b)) --------------

length(final_song1_filter) % 2-null filter: 5 coefficients

length(cascaded_song2_filtering_coeffs) % 6-null filter: 13 coefficients

length(common_lowpass_filter.Coefficients) % designfilt: 256 coefficients

length(lpf_object.Coefficients) % lowpass(): 53 coefficients

% -------------- Timing each implementation (3.2(b)(i)(c)) --------------

tic; % start the timer
conv(mystSig, final_song1_filter, 'same'); % execute the 2-null filter
t_2null = toc % stop the timer and store the duration

tic; % start the timer
conv(mystSig, cascaded_song2_filtering_coeffs, 'same'); % execute the 6-null filter
t_6null = toc % stop the timer and store the duration

tic; % start the timer
conv(demodulated_song1, common_lowpass_filter.Coefficients, 'same'); % execute the designfilt lowpass filter
t_designfilt = toc % stop the timer and store the duration

tic; % start the timer
lp_timing_output = lowpass(demodulated_song1, 2400, fsm); % execute the lowpass() filter
t_lowpass = toc % stop the timer and store the duration

% -------------------------------------------------------------------------

%% Helper function - compute nulling FIR filter coefficients

% Instead of providing 'wo' for e^jw0, we are given f0 and fs, so we
% compute w0, and use that to return coefficients of an LTI filter that is
% designed to nullify +- wo frequencies.

% Derivation of "compute nulling FIR filter coefficients" can be found in
% Appendix A of the report.

function coeffs_numer = compute_coeffs_nullingFIR(f0, fs) 

% nulling FIR filter:
%   REMOVES (nulls out) frequency content at specified frequency, f0
%
% inputs:
%   f0 = nulling frequency (Hz)
%   fs = sampling frequency (Hz)
%
% outputs:
%   coeffs_numer = numerator coefficients for FIR filter
%
% notes:
%   recall that for FIR filter, denominator coefficient is scalar 1

    % Compute discrete time frequency in radians
    w0 = 2 * pi * f0 / fs; % calculate w0
    
    % Compute zeros from given frequencies
    z0      = exp(1j*w0);
    z0_conj = exp(1j*-w0);
    
    % Compute numerator coefficients for zeros
    numerator_coefficients = poly([z0, z0_conj]); % returns the coefficients of the final factored form (1 -2cos(w0) 1)
    
    % Generate z-vector for filter
    z_placeholder_vector = ones(length(numerator_coefficients), 1); % gives columns of ones, so we can convert coefficients to equations

    % Compute the normalization constant, C
    C = 1/abs(numerator_coefficients*z_placeholder_vector); % calculated so the filter can have a magnitude response of 1 at DC (no frequency component)
    
    % Compute the normalized coefficients of filter
    coeffs_numer = C*numerator_coefficients; % returns coefficients, and also making sure null frequencies are not manipulated.

end