package irvine.oeis;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

import irvine.math.z.Z;

/**
 * Operate on two or more sequences as sets
 * and return the result of the set operation(s) as the target sequence.
 * <ul>
 * <li>A = B u C = B union C</li>
 * <li>A = B x C = B intersection C</li>
 * <li>A = B - C = B minus C (set difference, complement of C with respect to B)</li>
 * </ul>
 * All involved sequences must be monotone (weakly increasing).
 * Often that condition is violated only be a few leading terms, in which case
 * the monotony can be achieved with the <code>.skip(), .prepend(), .adjust()</code> method suffixes.
 * @author Georg Fischer
 */
public class SetOperator extends AbstractSequence {

  private final Sequence[] mSeqs;
  private final Z[] mTerms;
  private int mOperation = UNION;
  /** Code for the intersection of two sets */
  public static final int INTERSECT = 1;
  /** Code for the set difference */
  public static final int MINUS = 2;
  /** Code for the union of two sets */
  public static final int UNION = 3;

  /**
   * Perform one set operation.
   * @param offset first index of target sequence
   * @param setExpression Strings "B-C" = "B/C", "B+C", "B*C" and so on.
   * @param seqList list of sequences
   */
  public SetOperator(final int offset, final String setExpression, final Sequence... seqList) {
    super(offset);
    String expr = setExpression.replaceAll(" ", "").toUpperCase();
    initParser();
    String[] postfix = parse(expr.split(""));
    if (debug >= 1) {
      System.out.println(String.join(",", postfix));
    }
    switch (expr) {
      case "B*C":
      case "BXC":
        mOperation = INTERSECT;
        break;
      case "B+C":
      case "BUC":
        mOperation = UNION;
        break;
      case "B-C":
      case "B/C":
        mOperation = MINUS;
        break;
      default:
      /*
        int ip = 0;
        while (++ip < parts.length) {
          String part = parts[ip];
        }
      */
        break;
    }
    final int slen = seqList.length;
    mSeqs = new Sequence[slen];
    mTerms = new Z[slen];
    for (int i = 0; i < slen; ++i) {
      mSeqs[i] = seqList[i];
      mTerms[i] = mSeqs[i].next();
    }

  }
 
  private static final int MAX_PRIO = 2906;
  private static Map<String, Integer> prios;
  private int debug = 2;

  /**
   * Initialize the data structures for <em>parse</em>.
   */
  private void initParser() {
    prios = new HashMap<>();
    // prios.put("(", MAX_PRIO);
    prios.put("X", 5);
    prios.put("*", 5);
    prios.put("/", 5);
    prios.put("-", 4);
    prios.put("U", 4);
    prios.put("+", 4);
  }

  private String[] parse(String[] tokens) {
    if (debug >= 1) {
      System.out.print("# tokens = " + String.join(" ", tokens) + "\n");
    }
    ArrayList<String> result = new ArrayList<>();
    List<String> stack = new ArrayList<>();
    for (int itok = 0; itok < tokens.length; itok++) {
      String token = tokens[itok];
      if (token.equals(" ")) { // ignore spaces
      } else if (token.matches("[B-N]")) {
        append(result, token); // sequence placeholders
      } else if (token.equals("(")) {
        stack.add(token);
      } else if (token.equals(")")) {
        popToOpenParen(stack, result);
        if (!stack.isEmpty() && top(stack).equals("(")) {
          stack.remove(stack.size() - 1);
        } else {
          System.out.print("missing corresponding \"(\"\n");
          break;
        }
      } else { // token should be an operator U+X*-/ with the top 2 arguments
        Integer prio = prios.get(token);
        if (prio == null) {
          System.out.print("wrong operator \"" + token + "\"\n");
          break;
        }
        while (!stack.isEmpty() && !top(stack).equals("(") && prios.get(top(stack)) >= prio) {
          append(result, popOr(stack, ""));
        }
        stack.add(token);
      }
    }
    while (!stack.isEmpty()) {
      append(result, popOr(stack, ""));
    }
    return result.toArray(new String[result.size()]);
  }

  private static void popToOpenParen(List<String> stack, List<String> result) {
    while (!stack.isEmpty() && !top(stack).equals("(")) {
      append(result, popOr(stack, ""));
    }
  }

  private static void append(List<String> result, String token) {
    result.add(token);
  }

  private static String top(List<String> stack) {
    return stack.get(stack.size() - 1);
  }

  private static <T> T popOr(List<T> stack, T fallback) {
    return stack.isEmpty() ? null : stack.remove(stack.size() - 1);
  }

  /**
   * Computes the next element of the target set.
   * @param operation operation to be performed: INTERSECT, MINUS, UNION.
   * @param ib index of first set / sequence
   * @param ic index of second set / sequence
   * @return next element in target set / sequence
   */
  private Z step(final int operation, final int ib, final int ic) {
    Z result;
    while (true) {
      final int cmp = mTerms[ib].compareTo(mTerms[ic]);
      switch (operation) {
        case INTERSECT:
          switch (cmp) {
            case 0:
              result = mTerms[ib];
              mTerms[ib] = mSeqs[ib].next();
              return result;
            case 1:
              mTerms[ic] = mSeqs[ic].next();
              break;
            case -1:
            default:
              mTerms[ib] = mSeqs[ib].next();
              break;
          }
          break;
        case UNION:
          switch (cmp) {
            case 0:
              result = mTerms[ib];
              mTerms[ib] = mSeqs[ib].next();
              mTerms[ic] = mSeqs[ic].next();
              return result;
            case 1:
              result = mTerms[ic];
              mTerms[ic] = mSeqs[ic].next();
              return result;
            case -1:
            default:
              result = mTerms[ib];
              mTerms[ib] = mSeqs[ib].next();
              return result;
          }
        case MINUS:
        default:
          // System.out.println("cmp=" + cmp + ", B=mTerms[" + ib + "]=" + mTerms[ib] + ", C=mTerms[" + ic + "]=" + mTerms[ic]);
          switch (cmp) {
            case 0:
              mTerms[ib] = mSeqs[ib].next();
              mTerms[ic] = mSeqs[ic].next();
              break;
            case 1:
              mTerms[ic] = mSeqs[ic].next();
              break;
            case -1:
            default:
              result = mTerms[ib];
              do {
                mTerms[ib] = mSeqs[ib].next();
              } while (mTerms[ib].equals(result));
              return result;
          }
          break;
      }
    }
  }

  @Override
  public Z next() {
    return step(mOperation, 0, 1);
  }
}
