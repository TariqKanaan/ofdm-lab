# مختبر OFDM: البادئة الدورية ومعادلة القناة · OFDM Lab

[English](#english)

<div dir="rtl">

مشروع تعليمي بلغة MATLAB / GNU Octave يحاكي وصلة OFDM عبر قناة متعددة المسارات. تقنية OFDM هي أساس Wi-Fi و4G و5G. لا يحتاج المشروع إلى أي حزم إضافية.

## أهداف التعلم

- بناء مرسل ومستقبل OFDM باستخدام IFFT وFFT.
- فهم كيف تمنع البادئة الدورية التداخل بين الرموز وبين الحوامل الفرعية.
- تطبيق المعادلة بمعامل واحد لكل حامل فرعي.
- تقدير القناة برمز تدريبي، ومقارنة المربعات الصغرى بتقليل الضوضاء بواسطة DFT.

## طريقة التشغيل

من مجلد المشروع نفّذ `test_ofdm` للتحقق من صحة الدوال، ثم `main` للمحاكاة، وقد تستغرق نحو دقيقة أو أكثر. تُحفظ الرسومات في `figures/` والأرقام في `results/ofdm_results.csv`.

## تمارين مقترحة للطلبة

1. زد عدد مسارات القناة إلى 20 وحدد أقصر بادئة كافية.
2. أضف معادل MMSE، وفسّر لماذا لا يحسّن معدل الخطأ لتعديل QPSK هنا.
3. ارسم توزيع نسبة الذروة إلى المتوسط (PAPR) لإشارة OFDM.
4. أضف انزياحاً في تردد الحامل وادرس التداخل بين الحوامل.

</div>

---

<a id="english"></a>

## English

A MATLAB / GNU Octave teaching project that simulates an OFDM link over a multipath channel. It shows how the cyclic prefix (CP) removes inter-symbol and inter-carrier interference, how a one-tap equaliser works, and what channel estimation costs. No toolboxes are needed.

**Run:** execute `test_ofdm`, then `main` from the project folder. The simulation may take a minute or more.

## النظام · System

| Parameter | Value |
|---|---|
| Subcarriers (FFT size) | 64 |
| Cyclic prefix | 0, 4, 8, 16 samples |
| Channel | 9-tap Rayleigh, exponential profile, constant over one frame |
| Frame | 1 pilot symbol + 20 data symbols |
| Modulation | QPSK for BER, 16-QAM for constellations |

With a CP of at least L − 1 = 8 samples, each subcarrier sees a single complex gain: $Y_k = H_k X_k + W_k$, so the equaliser is $\hat X_k = Y_k / \hat H_k$.

## النتائج · Results

One run in GNU Octave with a fixed seed; MATLAB values may differ slightly.

| E<sub>b</sub>/N<sub>0</sub> (dB) | CP = 0 | CP = 4 | CP = 8 | CP = 16 | Theory |
|---|---|---|---|---|---|
| 10 | 4.4e-02 | 2.8e-02 | 2.3e-02 | 2.3e-02 | 2.3e-02 |
| 20 | 2.2e-02 | 6.7e-03 | 2.5e-03 | 2.5e-03 | 2.5e-03 |
| 30 | 2.0e-02 | 4.5e-03 | 2.6e-04 | 2.6e-04 | 2.5e-04 |

- A short CP (0 or 4) leaves an error floor that more transmit power does not remove.
- CP = 8 is already enough for this channel and matches Rayleigh theory.
- At BER = 10<sup>-2</sup>, least-squares estimation costs about 3.0 dB and DFT denoising about 0.6 dB, compared with perfect channel knowledge.

![Channel](figures/1_channel.png)
![Constellations](figures/2_constellations.png)
![Cyclic prefix](figures/3_ber_cyclic_prefix.png)
![Channel estimation](figures/4_ber_channel_estimation.png)

## Assumptions · الافتراضات

Perfect time and frequency synchronisation, and a channel that does not change within a frame. E<sub>b</sub>/N<sub>0</sub> does not count the energy spent on the CP and the pilot. DFT denoising assumes the channel length is known.

## Author · المؤلف

د. طارق كنعان · Dr. Tariq Kanaan
