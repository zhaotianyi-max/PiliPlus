import 'package:PiliPlus/models/common/video/cdn_type.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cosov =
      'https://upos-sz-mirrorcosov.bilivideo.com/upgcxcode/01/video.m4s'
      '?os=cosovbv&upsig=cosov-signature';
  const akamai =
      'https://upos-hz-mirrorakam.akamaized.net/upgcxcode/01/video.m4s'
      '?os=akam&upsig=akamai-signature&hdnts=exp%3D123~hmac%3Dabc&x=one%2btwo';
  const mcdn = 'https://example.mcdn.bilivideo.cn:4483/v1/resource/video.m4s';

  setUp(() {
    VideoUtils.cdnService = CDNService.akamai;
    VideoUtils.disableAudioCDN = false;
  });

  test('Akamai selects its signed backup without changing any bytes', () {
    expect(VideoUtils.getCdnUrl([cosov, akamai]), akamai);
  });

  test('Akamai keeps a signed primary URL', () {
    expect(VideoUtils.getCdnUrl([akamai, cosov]), akamai);
  });

  test('Akamai finds its backup after a relay URL', () {
    expect(VideoUtils.getCdnUrl([mcdn, cosov, akamai]), akamai);
  });

  test('missing Akamai backup preserves the original primary URL', () {
    expect(VideoUtils.getCdnUrl([cosov]), cosov);
    expect(VideoUtils.getCdnUrl([mcdn, cosov]), mcdn);
  });

  test('Akamai selects the signed audio backup too', () {
    expect(VideoUtils.getCdnUrl([cosov, akamai], isAudio: true), akamai);
  });

  test('disabled audio CDN still keeps the original audio mirror', () {
    VideoUtils.disableAudioCDN = true;
    expect(VideoUtils.getCdnUrl([cosov, akamai], isAudio: true), cosov);
    expect(VideoUtils.getCdnUrl([cosov, akamai]), akamai);
  });

  test('base and backup selection retain their existing behavior', () {
    expect(
      VideoUtils.getCdnUrl([
        mcdn,
        cosov,
        akamai,
      ], defaultCDNService: CDNService.baseUrl),
      mcdn,
    );
    expect(
      VideoUtils.getCdnUrl([
        mcdn,
        cosov,
        akamai,
      ], defaultCDNService: CDNService.backupUrl),
      cosov,
    );
  });

  test('other configured mirrors retain their existing behavior', () {
    expect(
      VideoUtils.getCdnUrl([cosov, akamai], defaultCDNService: CDNService.ali),
      Uri.parse(cosov).replace(host: CDNService.ali.host).toString(),
    );
  });

  test('Akamai hostname must match exactly', () {
    const lookalike =
        'https://upos-hz-mirrorakam.akamaized.net.example.com/video.m4s';
    expect(VideoUtils.getCdnUrl([cosov, lookalike, akamai]), akamai);
    expect(VideoUtils.getCdnUrl([cosov, lookalike]), cosov);
  });

  test(
    'mcdn upgcxcode replacement resets custom port and scheme to https:443',
    () {
      const mcdn8082 =
          'http://xy1x2x3x4xy.mcdn.bilivideo.cn:8082/upgcxcode/01/audio.m4s'
          '?os=mcdn&upsig=sig&orderid=1,3';
      const mcdn4483 =
          'https://example.edge.mountaintoys.cn:4483/upgcxcode/01/audio.m4s'
          '?os=mcdn&upsig=sig&orderid=1,3';

      expect(
        VideoUtils.getCdnUrl([
          mcdn8082,
          mcdn4483,
        ], defaultCDNService: CDNService.ali),
        'https://upos-sz-mirrorali.bilivideo.com/upgcxcode/01/audio.m4s'
        '?os=mcdn&upsig=sig&orderid=1,3',
      );
      expect(
        VideoUtils.getCdnUrl([
          mcdn8082,
          mcdn4483,
        ], defaultCDNService: CDNService.cos),
        'https://upos-sz-mirrorcos.bilivideo.com/upgcxcode/01/audio.m4s'
        '?os=mcdn&upsig=sig&orderid=1,3',
      );
      expect(
        VideoUtils.getCdnUrl([mcdn8082], defaultCDNService: CDNService.ali),
        'https://upos-sz-mirrorali.bilivideo.com/upgcxcode/01/audio.m4s'
        '?os=mcdn&upsig=sig&orderid=1,3',
      );
    },
  );

  test(
    'mcdn upgcxcode fallback with backupUrl or disabled audio CDN uses ali:443',
    () {
      const mcdn4483 =
          'https://example.edge.mountaintoys.cn:4483/upgcxcode/01/audio.m4s'
          '?os=mcdn&upsig=sig';

      expect(
        VideoUtils.getCdnUrl([
          mcdn4483,
        ], defaultCDNService: CDNService.backupUrl),
        'https://upos-sz-mirrorali.bilivideo.com/upgcxcode/01/audio.m4s'
        '?os=mcdn&upsig=sig',
      );

      VideoUtils.disableAudioCDN = true;
      expect(
        VideoUtils.getCdnUrl(
          [mcdn4483],
          defaultCDNService: CDNService.cos,
          isAudio: true,
        ),
        'https://upos-sz-mirrorali.bilivideo.com/upgcxcode/01/audio.m4s'
        '?os=mcdn&upsig=sig',
      );
    },
  );
}
