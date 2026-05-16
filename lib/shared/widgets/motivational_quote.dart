
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

const _quotes=[
  ('"The successful warrior is the average person with laser-like focus."','Bruce Lee'),
  ('"Starve your distractions. Feed your focus."','Unknown'),
  ('"Where focus goes, energy flows."','Tony Robbins'),
  ('"Do not dwell in the past, concentrate the mind on the present moment."','Buddha'),
  ('"Focus on being productive instead of busy."','Tim Ferriss'),
  ('"The secret of getting ahead is getting started."','Mark Twain'),
  ('"Your future is created by what you do today, not tomorrow."','Robert Kiyosaki'),
  ('"Energy flows where attention goes."','Michael Beckwith'),
  ('"It is not that I am so smart. It is just that I stay with problems longer."','Albert Einstein'),
  ('"Almost everything will work again if you unplug it for a few minutes."','Anne Lamott'),
  ('"You have power over your mind, not outside events."','Marcus Aurelius'),
  ('"Concentration is the root of all the higher abilities in man."','Bruce Lee'),
];

class MotivationalQuoteWidget extends StatelessWidget {
  const MotivationalQuoteWidget({super.key});
  @override
  Widget build(BuildContext context){
    final theme=Theme.of(context);
    final idx=DateTime.now().difference(DateTime(DateTime.now().year,1,1)).inDays%_quotes.length;
    final (quote,author)=_quotes[idx];
    return Container(
      padding:const EdgeInsets.all(AppSpacing.md),
      decoration:BoxDecoration(color:theme.colorScheme.primary.withOpacity(0.05),
        borderRadius:BorderRadius.circular(AppRadius.lg),
        border:Border.all(color:theme.colorScheme.primary.withOpacity(0.12))),
      child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('"',style:TextStyle(fontSize:36,height:0.8,color:theme.colorScheme.primary.withOpacity(0.25),fontWeight:FontWeight.w900)),
        const SizedBox(width:AppSpacing.sm),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(quote.replaceAll('"','').replaceAll('\u201C','').replaceAll('\u201D',''),
            style:theme.textTheme.bodyMedium?.copyWith(fontStyle:FontStyle.italic,
              color:theme.colorScheme.onSurface.withOpacity(0.8),height:1.5)),
          const SizedBox(height:6),
          Text('— $author',style:theme.textTheme.bodySmall?.copyWith(
            color:theme.colorScheme.primary.withOpacity(0.7),fontWeight:FontWeight.w600)),
        ]))
      ]));
  }
}
