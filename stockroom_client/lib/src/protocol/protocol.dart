/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'catalog/product_category.dart' as _imfzopnj;
import 'catalog/product_details.dart' as _iyzr4vr9;
import 'catalog/product_error.dart' as _i5dqoqhc;
import 'catalog/product_input.dart' as _i5nkar4i;
import 'catalog/product_page.dart' as _ifn227yg;
import 'dashboard/daily_revenue.dart' as _i5g9cswm;
import 'dashboard/dashboard_error.dart' as _i0xl213i;
import 'dashboard/dashboard_finances.dart' as _ixu1j9sg;
import 'dashboard/dashboard_summary.dart' as _i3wz8gxu;
import 'dashboard/low_stock_product.dart' as _ieenwgit;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'membership_role.dart' as _iur1rrwm;
import 'reports/report_error.dart' as _ih9kzjpt;
import 'reports/sales_report_page.dart' as _isjy0y80;
import 'sales/cart_line_input.dart' as _iz4ubkvd;
import 'sales/sale_command.dart' as _ijl1sx2l;
import 'sales/sale_details.dart' as _ifnqvt8d;
import 'sales/sale_error.dart' as _ic40wqmn;
import 'sales/sale_line_details.dart' as _ikzxpo5y;
import 'sales/sale_page.dart' as _ih7tmk96;
import 'sales/sale_query.dart' as _iqxvwq0q;
import 'sales/sale_summary.dart' as _ijc92h1g;
import 'session/access_denied.dart' as _im82x1wp;
import 'session/session_context.dart' as _ilkhvn4y;
import 'stock/adjustment_command.dart' as _iwfw834j;
import 'stock/movement_page.dart' as _ibmqpqf8;
import 'stock/movement_query.dart' as _i8gobowz;
import 'stock/movement_result.dart' as _i27mxcok;
import 'stock/movement_type.dart' as _iu46gsdm;
import 'stock/receipt_command.dart' as _iu65y5ng;
import 'stock/stock_error.dart' as _i46ztnyk;
export 'catalog/product_category.dart';
export 'catalog/product_details.dart';
export 'catalog/product_error.dart';
export 'catalog/product_input.dart';
export 'catalog/product_page.dart';
export 'dashboard/daily_revenue.dart';
export 'dashboard/dashboard_error.dart';
export 'dashboard/dashboard_finances.dart';
export 'dashboard/dashboard_summary.dart';
export 'dashboard/low_stock_product.dart';
export 'greetings/greeting.dart';
export 'membership_role.dart';
export 'reports/report_error.dart';
export 'reports/sales_report_page.dart';
export 'sales/cart_line_input.dart';
export 'sales/sale_command.dart';
export 'sales/sale_details.dart';
export 'sales/sale_error.dart';
export 'sales/sale_line_details.dart';
export 'sales/sale_page.dart';
export 'sales/sale_query.dart';
export 'sales/sale_summary.dart';
export 'session/access_denied.dart';
export 'session/session_context.dart';
export 'stock/adjustment_command.dart';
export 'stock/movement_page.dart';
export 'stock/movement_query.dart';
export 'stock/movement_result.dart';
export 'stock/movement_type.dart';
export 'stock/receipt_command.dart';
export 'stock/stock_error.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_imfzopnj.ProductCategory>,
          _isc.getType<_iyzr4vr9.ProductDetails>,
          _isc.getType<_i5dqoqhc.ProductError>,
          _isc.getType<_i5nkar4i.ProductInput>,
          _isc.getType<_ifn227yg.ProductPage>,
          _isc.getType<_i5g9cswm.DailyRevenue>,
          _isc.getType<_i0xl213i.DashboardError>,
          _isc.getType<_ixu1j9sg.DashboardFinances>,
          _isc.getType<_i3wz8gxu.DashboardSummary>,
          _isc.getType<_ieenwgit.LowStockProduct>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_iur1rrwm.MembershipRole>,
          _isc.getType<_ih9kzjpt.ReportError>,
          _isc.getType<_isjy0y80.SalesReportPage>,
          _isc.getType<_iz4ubkvd.CartLineInput>,
          _isc.getType<_ijl1sx2l.SaleCommand>,
          _isc.getType<_ifnqvt8d.SaleDetails>,
          _isc.getType<_ic40wqmn.SaleError>,
          _isc.getType<_ikzxpo5y.SaleLineDetails>,
          _isc.getType<_ih7tmk96.SalePage>,
          _isc.getType<_iqxvwq0q.SaleQuery>,
          _isc.getType<_ijc92h1g.SaleSummary>,
          _isc.getType<_im82x1wp.AccessDenied>,
          _isc.getType<_ilkhvn4y.SessionContext>,
          _isc.getType<_iwfw834j.AdjustmentCommand>,
          _isc.getType<_ibmqpqf8.MovementPage>,
          _isc.getType<_i8gobowz.MovementQuery>,
          _isc.getType<_i27mxcok.MovementResult>,
          _isc.getType<_iu46gsdm.MovementType>,
          _isc.getType<_iu65y5ng.ReceiptCommand>,
          _isc.getType<_i46ztnyk.StockError>,
          _isc.getType<_imfzopnj.ProductCategory?>,
          _isc.getType<_iyzr4vr9.ProductDetails?>,
          _isc.getType<_i5dqoqhc.ProductError?>,
          _isc.getType<_i5nkar4i.ProductInput?>,
          _isc.getType<_ifn227yg.ProductPage?>,
          _isc.getType<_i5g9cswm.DailyRevenue?>,
          _isc.getType<_i0xl213i.DashboardError?>,
          _isc.getType<_ixu1j9sg.DashboardFinances?>,
          _isc.getType<_i3wz8gxu.DashboardSummary?>,
          _isc.getType<_ieenwgit.LowStockProduct?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_iur1rrwm.MembershipRole?>,
          _isc.getType<_ih9kzjpt.ReportError?>,
          _isc.getType<_isjy0y80.SalesReportPage?>,
          _isc.getType<_iz4ubkvd.CartLineInput?>,
          _isc.getType<_ijl1sx2l.SaleCommand?>,
          _isc.getType<_ifnqvt8d.SaleDetails?>,
          _isc.getType<_ic40wqmn.SaleError?>,
          _isc.getType<_ikzxpo5y.SaleLineDetails?>,
          _isc.getType<_ih7tmk96.SalePage?>,
          _isc.getType<_iqxvwq0q.SaleQuery?>,
          _isc.getType<_ijc92h1g.SaleSummary?>,
          _isc.getType<_im82x1wp.AccessDenied?>,
          _isc.getType<_ilkhvn4y.SessionContext?>,
          _isc.getType<_iwfw834j.AdjustmentCommand?>,
          _isc.getType<_ibmqpqf8.MovementPage?>,
          _isc.getType<_i8gobowz.MovementQuery?>,
          _isc.getType<_i27mxcok.MovementResult?>,
          _isc.getType<_iu46gsdm.MovementType?>,
          _isc.getType<_iu65y5ng.ReceiptCommand?>,
          _isc.getType<_i46ztnyk.StockError?>,
          _isc.getType<List<_iyzr4vr9.ProductDetails>>,
          _isc.getType<List<_i5g9cswm.DailyRevenue>>,
          _isc.getType<List<_ieenwgit.LowStockProduct>>,
          _isc.getType<List<_ijc92h1g.SaleSummary>>,
          _isc.getType<List<_iz4ubkvd.CartLineInput>>,
          _isc.getType<List<_ikzxpo5y.SaleLineDetails>>,
          _isc.getType<List<_i27mxcok.MovementResult>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'ProductCategory',
          'ProductDetails',
          'ProductError',
          'ProductInput',
          'ProductPage',
          'DailyRevenue',
          'DashboardError',
          'DashboardFinances',
          'DashboardSummary',
          'LowStockProduct',
          'Greeting',
          'MembershipRole',
          'ReportError',
          'SalesReportPage',
          'CartLineInput',
          'SaleCommand',
          'SaleDetails',
          'SaleError',
          'SaleLineDetails',
          'SalePage',
          'SaleQuery',
          'SaleSummary',
          'AccessDenied',
          'SessionContext',
          'AdjustmentCommand',
          'MovementPage',
          'MovementQuery',
          'MovementResult',
          'MovementType',
          'ReceiptCommand',
          'StockError',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _imfzopnj.ProductCategory) {
      return _imfzopnj.ProductCategory.fromJson(data) as T;
    }
    if (t == _iyzr4vr9.ProductDetails) {
      return _iyzr4vr9.ProductDetails.fromJson(data) as T;
    }
    if (t == _i5dqoqhc.ProductError) {
      return _i5dqoqhc.ProductError.fromJson(data) as T;
    }
    if (t == _i5nkar4i.ProductInput) {
      return _i5nkar4i.ProductInput.fromJson(data) as T;
    }
    if (t == _ifn227yg.ProductPage) {
      return _ifn227yg.ProductPage.fromJson(data) as T;
    }
    if (t == _i5g9cswm.DailyRevenue) {
      return _i5g9cswm.DailyRevenue.fromJson(data) as T;
    }
    if (t == _i0xl213i.DashboardError) {
      return _i0xl213i.DashboardError.fromJson(data) as T;
    }
    if (t == _ixu1j9sg.DashboardFinances) {
      return _ixu1j9sg.DashboardFinances.fromJson(data) as T;
    }
    if (t == _i3wz8gxu.DashboardSummary) {
      return _i3wz8gxu.DashboardSummary.fromJson(data) as T;
    }
    if (t == _ieenwgit.LowStockProduct) {
      return _ieenwgit.LowStockProduct.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _iur1rrwm.MembershipRole) {
      return _iur1rrwm.MembershipRole.fromJson(data) as T;
    }
    if (t == _ih9kzjpt.ReportError) {
      return _ih9kzjpt.ReportError.fromJson(data) as T;
    }
    if (t == _isjy0y80.SalesReportPage) {
      return _isjy0y80.SalesReportPage.fromJson(data) as T;
    }
    if (t == _iz4ubkvd.CartLineInput) {
      return _iz4ubkvd.CartLineInput.fromJson(data) as T;
    }
    if (t == _ijl1sx2l.SaleCommand) {
      return _ijl1sx2l.SaleCommand.fromJson(data) as T;
    }
    if (t == _ifnqvt8d.SaleDetails) {
      return _ifnqvt8d.SaleDetails.fromJson(data) as T;
    }
    if (t == _ic40wqmn.SaleError) {
      return _ic40wqmn.SaleError.fromJson(data) as T;
    }
    if (t == _ikzxpo5y.SaleLineDetails) {
      return _ikzxpo5y.SaleLineDetails.fromJson(data) as T;
    }
    if (t == _ih7tmk96.SalePage) {
      return _ih7tmk96.SalePage.fromJson(data) as T;
    }
    if (t == _iqxvwq0q.SaleQuery) {
      return _iqxvwq0q.SaleQuery.fromJson(data) as T;
    }
    if (t == _ijc92h1g.SaleSummary) {
      return _ijc92h1g.SaleSummary.fromJson(data) as T;
    }
    if (t == _im82x1wp.AccessDenied) {
      return _im82x1wp.AccessDenied.fromJson(data) as T;
    }
    if (t == _ilkhvn4y.SessionContext) {
      return _ilkhvn4y.SessionContext.fromJson(data) as T;
    }
    if (t == _iwfw834j.AdjustmentCommand) {
      return _iwfw834j.AdjustmentCommand.fromJson(data) as T;
    }
    if (t == _ibmqpqf8.MovementPage) {
      return _ibmqpqf8.MovementPage.fromJson(data) as T;
    }
    if (t == _i8gobowz.MovementQuery) {
      return _i8gobowz.MovementQuery.fromJson(data) as T;
    }
    if (t == _i27mxcok.MovementResult) {
      return _i27mxcok.MovementResult.fromJson(data) as T;
    }
    if (t == _iu46gsdm.MovementType) {
      return _iu46gsdm.MovementType.fromJson(data) as T;
    }
    if (t == _iu65y5ng.ReceiptCommand) {
      return _iu65y5ng.ReceiptCommand.fromJson(data) as T;
    }
    if (t == _i46ztnyk.StockError) {
      return _i46ztnyk.StockError.fromJson(data) as T;
    }
    if (t == _isc.getType<_imfzopnj.ProductCategory?>()) {
      return (data != null ? _imfzopnj.ProductCategory.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iyzr4vr9.ProductDetails?>()) {
      return (data != null ? _iyzr4vr9.ProductDetails.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i5dqoqhc.ProductError?>()) {
      return (data != null ? _i5dqoqhc.ProductError.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5nkar4i.ProductInput?>()) {
      return (data != null ? _i5nkar4i.ProductInput.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifn227yg.ProductPage?>()) {
      return (data != null ? _ifn227yg.ProductPage.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i5g9cswm.DailyRevenue?>()) {
      return (data != null ? _i5g9cswm.DailyRevenue.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i0xl213i.DashboardError?>()) {
      return (data != null ? _i0xl213i.DashboardError.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ixu1j9sg.DashboardFinances?>()) {
      return (data != null ? _ixu1j9sg.DashboardFinances.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i3wz8gxu.DashboardSummary?>()) {
      return (data != null ? _i3wz8gxu.DashboardSummary.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ieenwgit.LowStockProduct?>()) {
      return (data != null ? _ieenwgit.LowStockProduct.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iur1rrwm.MembershipRole?>()) {
      return (data != null ? _iur1rrwm.MembershipRole.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ih9kzjpt.ReportError?>()) {
      return (data != null ? _ih9kzjpt.ReportError.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_isjy0y80.SalesReportPage?>()) {
      return (data != null ? _isjy0y80.SalesReportPage.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iz4ubkvd.CartLineInput?>()) {
      return (data != null ? _iz4ubkvd.CartLineInput.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ijl1sx2l.SaleCommand?>()) {
      return (data != null ? _ijl1sx2l.SaleCommand.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifnqvt8d.SaleDetails?>()) {
      return (data != null ? _ifnqvt8d.SaleDetails.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ic40wqmn.SaleError?>()) {
      return (data != null ? _ic40wqmn.SaleError.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ikzxpo5y.SaleLineDetails?>()) {
      return (data != null ? _ikzxpo5y.SaleLineDetails.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ih7tmk96.SalePage?>()) {
      return (data != null ? _ih7tmk96.SalePage.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iqxvwq0q.SaleQuery?>()) {
      return (data != null ? _iqxvwq0q.SaleQuery.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ijc92h1g.SaleSummary?>()) {
      return (data != null ? _ijc92h1g.SaleSummary.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_im82x1wp.AccessDenied?>()) {
      return (data != null ? _im82x1wp.AccessDenied.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ilkhvn4y.SessionContext?>()) {
      return (data != null ? _ilkhvn4y.SessionContext.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iwfw834j.AdjustmentCommand?>()) {
      return (data != null ? _iwfw834j.AdjustmentCommand.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ibmqpqf8.MovementPage?>()) {
      return (data != null ? _ibmqpqf8.MovementPage.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i8gobowz.MovementQuery?>()) {
      return (data != null ? _i8gobowz.MovementQuery.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i27mxcok.MovementResult?>()) {
      return (data != null ? _i27mxcok.MovementResult.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iu46gsdm.MovementType?>()) {
      return (data != null ? _iu46gsdm.MovementType.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iu65y5ng.ReceiptCommand?>()) {
      return (data != null ? _iu65y5ng.ReceiptCommand.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i46ztnyk.StockError?>()) {
      return (data != null ? _i46ztnyk.StockError.fromJson(data) : null) as T;
    }
    if (t == List<_iyzr4vr9.ProductDetails>) {
      return (data as List)
              .map((e) => deserialize<_iyzr4vr9.ProductDetails>(e))
              .toList()
          as T;
    }
    if (t == List<_i5g9cswm.DailyRevenue>) {
      return (data as List)
              .map((e) => deserialize<_i5g9cswm.DailyRevenue>(e))
              .toList()
          as T;
    }
    if (t == List<_ieenwgit.LowStockProduct>) {
      return (data as List)
              .map((e) => deserialize<_ieenwgit.LowStockProduct>(e))
              .toList()
          as T;
    }
    if (t == List<_ijc92h1g.SaleSummary>) {
      return (data as List)
              .map((e) => deserialize<_ijc92h1g.SaleSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_iz4ubkvd.CartLineInput>) {
      return (data as List)
              .map((e) => deserialize<_iz4ubkvd.CartLineInput>(e))
              .toList()
          as T;
    }
    if (t == List<_ikzxpo5y.SaleLineDetails>) {
      return (data as List)
              .map((e) => deserialize<_ikzxpo5y.SaleLineDetails>(e))
              .toList()
          as T;
    }
    if (t == List<_i27mxcok.MovementResult>) {
      return (data as List)
              .map((e) => deserialize<_i27mxcok.MovementResult>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _imfzopnj.ProductCategory => 'ProductCategory',
      _iyzr4vr9.ProductDetails => 'ProductDetails',
      _i5dqoqhc.ProductError => 'ProductError',
      _i5nkar4i.ProductInput => 'ProductInput',
      _ifn227yg.ProductPage => 'ProductPage',
      _i5g9cswm.DailyRevenue => 'DailyRevenue',
      _i0xl213i.DashboardError => 'DashboardError',
      _ixu1j9sg.DashboardFinances => 'DashboardFinances',
      _i3wz8gxu.DashboardSummary => 'DashboardSummary',
      _ieenwgit.LowStockProduct => 'LowStockProduct',
      _izw8z7ou.Greeting => 'Greeting',
      _iur1rrwm.MembershipRole => 'MembershipRole',
      _ih9kzjpt.ReportError => 'ReportError',
      _isjy0y80.SalesReportPage => 'SalesReportPage',
      _iz4ubkvd.CartLineInput => 'CartLineInput',
      _ijl1sx2l.SaleCommand => 'SaleCommand',
      _ifnqvt8d.SaleDetails => 'SaleDetails',
      _ic40wqmn.SaleError => 'SaleError',
      _ikzxpo5y.SaleLineDetails => 'SaleLineDetails',
      _ih7tmk96.SalePage => 'SalePage',
      _iqxvwq0q.SaleQuery => 'SaleQuery',
      _ijc92h1g.SaleSummary => 'SaleSummary',
      _im82x1wp.AccessDenied => 'AccessDenied',
      _ilkhvn4y.SessionContext => 'SessionContext',
      _iwfw834j.AdjustmentCommand => 'AdjustmentCommand',
      _ibmqpqf8.MovementPage => 'MovementPage',
      _i8gobowz.MovementQuery => 'MovementQuery',
      _i27mxcok.MovementResult => 'MovementResult',
      _iu46gsdm.MovementType => 'MovementType',
      _iu65y5ng.ReceiptCommand => 'ReceiptCommand',
      _i46ztnyk.StockError => 'StockError',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('stockroom.', '');
    }

    switch (data) {
      case _imfzopnj.ProductCategory():
        return 'ProductCategory';
      case _iyzr4vr9.ProductDetails():
        return 'ProductDetails';
      case _i5dqoqhc.ProductError():
        return 'ProductError';
      case _i5nkar4i.ProductInput():
        return 'ProductInput';
      case _ifn227yg.ProductPage():
        return 'ProductPage';
      case _i5g9cswm.DailyRevenue():
        return 'DailyRevenue';
      case _i0xl213i.DashboardError():
        return 'DashboardError';
      case _ixu1j9sg.DashboardFinances():
        return 'DashboardFinances';
      case _i3wz8gxu.DashboardSummary():
        return 'DashboardSummary';
      case _ieenwgit.LowStockProduct():
        return 'LowStockProduct';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _iur1rrwm.MembershipRole():
        return 'MembershipRole';
      case _ih9kzjpt.ReportError():
        return 'ReportError';
      case _isjy0y80.SalesReportPage():
        return 'SalesReportPage';
      case _iz4ubkvd.CartLineInput():
        return 'CartLineInput';
      case _ijl1sx2l.SaleCommand():
        return 'SaleCommand';
      case _ifnqvt8d.SaleDetails():
        return 'SaleDetails';
      case _ic40wqmn.SaleError():
        return 'SaleError';
      case _ikzxpo5y.SaleLineDetails():
        return 'SaleLineDetails';
      case _ih7tmk96.SalePage():
        return 'SalePage';
      case _iqxvwq0q.SaleQuery():
        return 'SaleQuery';
      case _ijc92h1g.SaleSummary():
        return 'SaleSummary';
      case _im82x1wp.AccessDenied():
        return 'AccessDenied';
      case _ilkhvn4y.SessionContext():
        return 'SessionContext';
      case _iwfw834j.AdjustmentCommand():
        return 'AdjustmentCommand';
      case _ibmqpqf8.MovementPage():
        return 'MovementPage';
      case _i8gobowz.MovementQuery():
        return 'MovementQuery';
      case _i27mxcok.MovementResult():
        return 'MovementResult';
      case _iu46gsdm.MovementType():
        return 'MovementType';
      case _iu65y5ng.ReceiptCommand():
        return 'ReceiptCommand';
      case _i46ztnyk.StockError():
        return 'StockError';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'ProductCategory') {
      return deserialize<_imfzopnj.ProductCategory>(data['data']);
    }
    if (dataClassName == 'ProductDetails') {
      return deserialize<_iyzr4vr9.ProductDetails>(data['data']);
    }
    if (dataClassName == 'ProductError') {
      return deserialize<_i5dqoqhc.ProductError>(data['data']);
    }
    if (dataClassName == 'ProductInput') {
      return deserialize<_i5nkar4i.ProductInput>(data['data']);
    }
    if (dataClassName == 'ProductPage') {
      return deserialize<_ifn227yg.ProductPage>(data['data']);
    }
    if (dataClassName == 'DailyRevenue') {
      return deserialize<_i5g9cswm.DailyRevenue>(data['data']);
    }
    if (dataClassName == 'DashboardError') {
      return deserialize<_i0xl213i.DashboardError>(data['data']);
    }
    if (dataClassName == 'DashboardFinances') {
      return deserialize<_ixu1j9sg.DashboardFinances>(data['data']);
    }
    if (dataClassName == 'DashboardSummary') {
      return deserialize<_i3wz8gxu.DashboardSummary>(data['data']);
    }
    if (dataClassName == 'LowStockProduct') {
      return deserialize<_ieenwgit.LowStockProduct>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'MembershipRole') {
      return deserialize<_iur1rrwm.MembershipRole>(data['data']);
    }
    if (dataClassName == 'ReportError') {
      return deserialize<_ih9kzjpt.ReportError>(data['data']);
    }
    if (dataClassName == 'SalesReportPage') {
      return deserialize<_isjy0y80.SalesReportPage>(data['data']);
    }
    if (dataClassName == 'CartLineInput') {
      return deserialize<_iz4ubkvd.CartLineInput>(data['data']);
    }
    if (dataClassName == 'SaleCommand') {
      return deserialize<_ijl1sx2l.SaleCommand>(data['data']);
    }
    if (dataClassName == 'SaleDetails') {
      return deserialize<_ifnqvt8d.SaleDetails>(data['data']);
    }
    if (dataClassName == 'SaleError') {
      return deserialize<_ic40wqmn.SaleError>(data['data']);
    }
    if (dataClassName == 'SaleLineDetails') {
      return deserialize<_ikzxpo5y.SaleLineDetails>(data['data']);
    }
    if (dataClassName == 'SalePage') {
      return deserialize<_ih7tmk96.SalePage>(data['data']);
    }
    if (dataClassName == 'SaleQuery') {
      return deserialize<_iqxvwq0q.SaleQuery>(data['data']);
    }
    if (dataClassName == 'SaleSummary') {
      return deserialize<_ijc92h1g.SaleSummary>(data['data']);
    }
    if (dataClassName == 'AccessDenied') {
      return deserialize<_im82x1wp.AccessDenied>(data['data']);
    }
    if (dataClassName == 'SessionContext') {
      return deserialize<_ilkhvn4y.SessionContext>(data['data']);
    }
    if (dataClassName == 'AdjustmentCommand') {
      return deserialize<_iwfw834j.AdjustmentCommand>(data['data']);
    }
    if (dataClassName == 'MovementPage') {
      return deserialize<_ibmqpqf8.MovementPage>(data['data']);
    }
    if (dataClassName == 'MovementQuery') {
      return deserialize<_i8gobowz.MovementQuery>(data['data']);
    }
    if (dataClassName == 'MovementResult') {
      return deserialize<_i27mxcok.MovementResult>(data['data']);
    }
    if (dataClassName == 'MovementType') {
      return deserialize<_iu46gsdm.MovementType>(data['data']);
    }
    if (dataClassName == 'ReceiptCommand') {
      return deserialize<_iu65y5ng.ReceiptCommand>(data['data']);
    }
    if (dataClassName == 'StockError') {
      return deserialize<_i46ztnyk.StockError>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('stockroom', this);
    _iacc.Protocol().registerHostProtocol('stockroom', this);
  }

  @override
  String getModuleName() => 'stockroom';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
