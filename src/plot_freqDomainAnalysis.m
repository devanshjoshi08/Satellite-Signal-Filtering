% FUNCTION plot_freqDomainAnalysis(s,fs,sType)
% PURPOSE:
%   This function plots the frequency represntation and spectrogram of a
%   given signal.
%
% INPUTS:
%   1)  s, a vector of size (N x 1), where N is the number of elements
%          s represents the signal to analyze%       
%   2) fs, a scalar
%          fs is the sampling frequency that signal s was generated with
%   3) sType, a string that describes the signal s
%             OPTIONAL INPUT TO FUNCTION
% OUTPUTS:
%   none (generates 2 plots)
%
% EXAMPLE CALLS TO FUNCTION...
%   1) plot_freqDomainAnalysis(s,fs)
%   2) plot_freqDomainAnalysis(s,fs,"Vibrato")
%
function plot_freqDomainAnalysis(s,fs,sType)

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %           Frequency Domain Representation of Signal                 %
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%    
    N                   = length(s);
    freqResolution      = fs / N;
    ff                  = (-fs/2):freqResolution:(fs/2)-freqResolution;
    fourierSeriesCoeffs = fft(s);
    fMagn               = abs(fftshift(fourierSeriesCoeffs));
    
    figure;
    plot(ff, fMagn);
    xlabel('frequency (Hz)');
    ylabel('Magnitude');
    if exist("sType","var")
        title(strcat("Frequency Domain Representation of "+sType+" Signal"));
    else
        title("Frequency Domain Representation of Signal");
    end

    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    %                       Spectrogram  of Signal                        %
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    N           = length(s);
    blockSize   = round(N/64);
    overlap     = round(0.875 * blockSize);

    figure;
    spectrogram(s, blockSize, overlap, 8*blockSize, fs, 'yaxis');
    if exist("sType","var")
        title(strcat("Spectrogram of "+sType+" Signal"));
    else
        title("Spectrogram of Signal");
    end
end