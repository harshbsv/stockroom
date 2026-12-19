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
import 'package:serverpod/protocol.dart' as _isp;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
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
import 'membership.dart' as _iu35fd1a;
import 'membership_role.dart' as _iur1rrwm;
import 'product.dart' as _i8ctgxfn;
import 'reports/report_error.dart' as _ih9kzjpt;
import 'reports/sales_report_page.dart' as _isjy0y80;
import 'sales/cart_line_input.dart' as _iz4ubkvd;
import 'sales/sale_command.dart' as _ijl1sx2l;
import 'sales/sale_details.dart' as _ifnqvt8d;
import 'sales/sale_error.dart' as _ic40wqmn;
import 'sales/sale_line.dart' as _i9s78gud;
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
import 'stock/sale.dart' as _icgzzu3v;
import 'stock/stock_error.dart' as _i46ztnyk;
import 'stock/stock_movement.dart' as _iq6rmlux;
import 'workspace.dart' as _io6eoug6;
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
export 'membership.dart';
export 'membership_role.dart';
export 'product.dart';
export 'reports/report_error.dart';
export 'reports/sales_report_page.dart';
export 'sales/cart_line_input.dart';
export 'sales/sale_command.dart';
export 'sales/sale_details.dart';
export 'sales/sale_error.dart';
export 'sales/sale_line.dart';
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
export 'stock/sale.dart';
export 'stock/stock_error.dart';
export 'stock/stock_movement.dart';
export 'workspace.dart';

class Protocol extends _is.DatabaseSerializationManager
    implements _is.DatabaseProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _is.ProtocolDeserialization get deserializationMetadata =>
      _is.ProtocolDeserialization.cached(
        this,
        types: const [
          _is.getType<_imfzopnj.ProductCategory>,
          _is.getType<_iyzr4vr9.ProductDetails>,
          _is.getType<_i5dqoqhc.ProductError>,
          _is.getType<_i5nkar4i.ProductInput>,
          _is.getType<_ifn227yg.ProductPage>,
          _is.getType<_i5g9cswm.DailyRevenue>,
          _is.getType<_i0xl213i.DashboardError>,
          _is.getType<_ixu1j9sg.DashboardFinances>,
          _is.getType<_i3wz8gxu.DashboardSummary>,
          _is.getType<_ieenwgit.LowStockProduct>,
          _is.getType<_izw8z7ou.Greeting>,
          _is.getType<_iu35fd1a.Membership>,
          _is.getType<_iur1rrwm.MembershipRole>,
          _is.getType<_i8ctgxfn.Product>,
          _is.getType<_ih9kzjpt.ReportError>,
          _is.getType<_isjy0y80.SalesReportPage>,
          _is.getType<_iz4ubkvd.CartLineInput>,
          _is.getType<_ijl1sx2l.SaleCommand>,
          _is.getType<_ifnqvt8d.SaleDetails>,
          _is.getType<_ic40wqmn.SaleError>,
          _is.getType<_i9s78gud.SaleLine>,
          _is.getType<_ikzxpo5y.SaleLineDetails>,
          _is.getType<_ih7tmk96.SalePage>,
          _is.getType<_iqxvwq0q.SaleQuery>,
          _is.getType<_ijc92h1g.SaleSummary>,
          _is.getType<_im82x1wp.AccessDenied>,
          _is.getType<_ilkhvn4y.SessionContext>,
          _is.getType<_iwfw834j.AdjustmentCommand>,
          _is.getType<_ibmqpqf8.MovementPage>,
          _is.getType<_i8gobowz.MovementQuery>,
          _is.getType<_i27mxcok.MovementResult>,
          _is.getType<_iu46gsdm.MovementType>,
          _is.getType<_iu65y5ng.ReceiptCommand>,
          _is.getType<_icgzzu3v.Sale>,
          _is.getType<_i46ztnyk.StockError>,
          _is.getType<_iq6rmlux.StockMovement>,
          _is.getType<_io6eoug6.Workspace>,
          _is.getType<_imfzopnj.ProductCategory?>,
          _is.getType<_iyzr4vr9.ProductDetails?>,
          _is.getType<_i5dqoqhc.ProductError?>,
          _is.getType<_i5nkar4i.ProductInput?>,
          _is.getType<_ifn227yg.ProductPage?>,
          _is.getType<_i5g9cswm.DailyRevenue?>,
          _is.getType<_i0xl213i.DashboardError?>,
          _is.getType<_ixu1j9sg.DashboardFinances?>,
          _is.getType<_i3wz8gxu.DashboardSummary?>,
          _is.getType<_ieenwgit.LowStockProduct?>,
          _is.getType<_izw8z7ou.Greeting?>,
          _is.getType<_iu35fd1a.Membership?>,
          _is.getType<_iur1rrwm.MembershipRole?>,
          _is.getType<_i8ctgxfn.Product?>,
          _is.getType<_ih9kzjpt.ReportError?>,
          _is.getType<_isjy0y80.SalesReportPage?>,
          _is.getType<_iz4ubkvd.CartLineInput?>,
          _is.getType<_ijl1sx2l.SaleCommand?>,
          _is.getType<_ifnqvt8d.SaleDetails?>,
          _is.getType<_ic40wqmn.SaleError?>,
          _is.getType<_i9s78gud.SaleLine?>,
          _is.getType<_ikzxpo5y.SaleLineDetails?>,
          _is.getType<_ih7tmk96.SalePage?>,
          _is.getType<_iqxvwq0q.SaleQuery?>,
          _is.getType<_ijc92h1g.SaleSummary?>,
          _is.getType<_im82x1wp.AccessDenied?>,
          _is.getType<_ilkhvn4y.SessionContext?>,
          _is.getType<_iwfw834j.AdjustmentCommand?>,
          _is.getType<_ibmqpqf8.MovementPage?>,
          _is.getType<_i8gobowz.MovementQuery?>,
          _is.getType<_i27mxcok.MovementResult?>,
          _is.getType<_iu46gsdm.MovementType?>,
          _is.getType<_iu65y5ng.ReceiptCommand?>,
          _is.getType<_icgzzu3v.Sale?>,
          _is.getType<_i46ztnyk.StockError?>,
          _is.getType<_iq6rmlux.StockMovement?>,
          _is.getType<_io6eoug6.Workspace?>,
          _is.getType<List<_iyzr4vr9.ProductDetails>>,
          _is.getType<List<_i5g9cswm.DailyRevenue>>,
          _is.getType<List<_ieenwgit.LowStockProduct>>,
          _is.getType<List<_ijc92h1g.SaleSummary>>,
          _is.getType<List<_iz4ubkvd.CartLineInput>>,
          _is.getType<List<_ikzxpo5y.SaleLineDetails>>,
          _is.getType<List<_i27mxcok.MovementResult>>,
        ],
        modules: const [
          _iais.Protocol.new,
          _iacs.Protocol.new,
          _isp.Protocol.new,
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
          'Membership',
          'MembershipRole',
          'Product',
          'ReportError',
          'SalesReportPage',
          'CartLineInput',
          'SaleCommand',
          'SaleDetails',
          'SaleError',
          'SaleLine',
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
          'Sale',
          'StockError',
          'StockMovement',
          'Workspace',
        ],
      );

  static List<_isp.TableDefinition> get targetTableDefinitions => [
    ..._ownTableDefinitions,
    ..._iais.Protocol().getOwnTableDefinitions(),
    ..._iacs.Protocol().getOwnTableDefinitions(),
    ..._isp.Protocol.targetTableDefinitions,
  ];

  static List<_isp.TableDefinition> get _ownTableDefinitions => [
    _isp.TableDefinition(
      name: 'membership',
      dartName: 'Membership',
      schema: 'public',
      module: 'stockroom',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'authUserId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'role',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MembershipRole',
        ),
        _isp.ColumnDefinition(
          name: 'active',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'membership_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'membership_fk_1',
          columns: ['authUserId'],
          referenceTable: 'serverpod_auth_core_user',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'membership_workspace_user',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'membership_user',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'membership_workspace_id',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'product',
      dartName: 'Product',
      schema: 'public',
      module: 'stockroom',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'sku',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'description',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'category',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'protocol:ProductCategory?',
        ),
        _isp.ColumnDefinition(
          name: 'unitCostMinor',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'sellingPriceMinor',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'onHand',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
          columnDefault: '0',
        ),
        _isp.ColumnDefinition(
          name: 'reorderThreshold',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'isActive',
          columnType: _isp.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
          columnDefault: 'true',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
        _isp.ColumnDefinition(
          name: 'updatedAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'product_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'product_workspace_sku',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'sku',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'product_workspace_catalog',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'isActive',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'name',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'product_workspace_id',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'sale',
      dartName: 'Sale',
      schema: 'public',
      module: 'stockroom',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'requestId',
          columnType: _isp.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _isp.ColumnDefinition(
          name: 'requestFingerprint',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'createdByMembershipId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'soldAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _isp.ColumnDefinition(
          name: 'currencyCode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'totalMinor',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'lineCount',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'sale_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'sale_fk_1',
          columns: ['createdByMembershipId'],
          referenceTable: 'membership',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'sale_workspace_request',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'requestId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'sale_history',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'soldAt',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'sale_workspace_id',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'sale_line',
      dartName: 'SaleLine',
      schema: 'public',
      module: 'stockroom',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'saleId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'productId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'skuSnapshot',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'productNameSnapshot',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'quantity',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'unitPriceMinor',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'lineTotalMinor',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'sale_line_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'sale_line_fk_1',
          columns: ['saleId'],
          referenceTable: 'sale',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'sale_line_fk_2',
          columns: ['productId'],
          referenceTable: 'product',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'sale_line_product',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'saleId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'productId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'sale_line_workspace_product',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'productId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'stock_movement',
      dartName: 'StockMovement',
      schema: 'public',
      module: 'stockroom',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'workspaceId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'productId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'actorMembershipId',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'type',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:MovementType',
        ),
        _isp.ColumnDefinition(
          name: 'quantityDelta',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'quantityBefore',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'quantityAfter',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _isp.ColumnDefinition(
          name: 'reason',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'saleId',
          columnType: _isp.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _isp.ColumnDefinition(
          name: 'manualRequestId',
          columnType: _isp.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _isp.ColumnDefinition(
          name: 'requestFingerprint',
          columnType: _isp.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [
        _isp.ForeignKeyDefinition(
          constraintName: 'stock_movement_fk_0',
          columns: ['workspaceId'],
          referenceTable: 'workspace',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'stock_movement_fk_1',
          columns: ['productId'],
          referenceTable: 'product',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'stock_movement_fk_2',
          columns: ['actorMembershipId'],
          referenceTable: 'membership',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _isp.ForeignKeyDefinition(
          constraintName: 'stock_movement_fk_3',
          columns: ['saleId'],
          referenceTable: 'sale',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _isp.ForeignKeyAction.noAction,
          onDelete: _isp.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _isp.IndexDefinition(
          indexName: 'movement_manual_request',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'manualRequestId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'movement_sale_product',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'saleId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'productId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'movement_product_history',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'productId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _isp.IndexDefinition(
          indexName: 'movement_workspace_history',
          tableSpace: null,
          elements: [
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'workspaceId',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
            _isp.IndexElementDefinition(
              type: _isp.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _isp.TableDefinition(
      name: 'workspace',
      dartName: 'Workspace',
      schema: 'public',
      module: 'stockroom',
      columns: [
        _isp.ColumnDefinition(
          name: 'id',
          columnType: _isp.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'serial',
        ),
        _isp.ColumnDefinition(
          name: 'name',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _isp.ColumnDefinition(
          name: 'currencyCode',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'INR\'',
        ),
        _isp.ColumnDefinition(
          name: 'timeZone',
          columnType: _isp.ColumnType.text,
          isNullable: false,
          dartType: 'String',
          columnDefault: '\'Asia/Kolkata\'',
        ),
        _isp.ColumnDefinition(
          name: 'createdAt',
          columnType: _isp.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
          columnDefault: 'now',
        ),
      ],
      foreignKeys: [],
      indexes: [],
      managed: true,
    ),
  ];

  static String? getClassNameFromObjectJson(dynamic data) =>
      _is.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _is.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _is.DeserializationClassNameNotFoundException catch (_) {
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
    if (t == _iu35fd1a.Membership) {
      return _iu35fd1a.Membership.fromJson(data) as T;
    }
    if (t == _iur1rrwm.MembershipRole) {
      return _iur1rrwm.MembershipRole.fromJson(data) as T;
    }
    if (t == _i8ctgxfn.Product) {
      return _i8ctgxfn.Product.fromJson(data) as T;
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
    if (t == _i9s78gud.SaleLine) {
      return _i9s78gud.SaleLine.fromJson(data) as T;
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
    if (t == _icgzzu3v.Sale) {
      return _icgzzu3v.Sale.fromJson(data) as T;
    }
    if (t == _i46ztnyk.StockError) {
      return _i46ztnyk.StockError.fromJson(data) as T;
    }
    if (t == _iq6rmlux.StockMovement) {
      return _iq6rmlux.StockMovement.fromJson(data) as T;
    }
    if (t == _io6eoug6.Workspace) {
      return _io6eoug6.Workspace.fromJson(data) as T;
    }
    if (t == _is.getType<_imfzopnj.ProductCategory?>()) {
      return (data != null ? _imfzopnj.ProductCategory.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iyzr4vr9.ProductDetails?>()) {
      return (data != null ? _iyzr4vr9.ProductDetails.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i5dqoqhc.ProductError?>()) {
      return (data != null ? _i5dqoqhc.ProductError.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5nkar4i.ProductInput?>()) {
      return (data != null ? _i5nkar4i.ProductInput.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ifn227yg.ProductPage?>()) {
      return (data != null ? _ifn227yg.ProductPage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i5g9cswm.DailyRevenue?>()) {
      return (data != null ? _i5g9cswm.DailyRevenue.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i0xl213i.DashboardError?>()) {
      return (data != null ? _i0xl213i.DashboardError.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ixu1j9sg.DashboardFinances?>()) {
      return (data != null ? _ixu1j9sg.DashboardFinances.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i3wz8gxu.DashboardSummary?>()) {
      return (data != null ? _i3wz8gxu.DashboardSummary.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ieenwgit.LowStockProduct?>()) {
      return (data != null ? _ieenwgit.LowStockProduct.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iu35fd1a.Membership?>()) {
      return (data != null ? _iu35fd1a.Membership.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iur1rrwm.MembershipRole?>()) {
      return (data != null ? _iur1rrwm.MembershipRole.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i8ctgxfn.Product?>()) {
      return (data != null ? _i8ctgxfn.Product.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ih9kzjpt.ReportError?>()) {
      return (data != null ? _ih9kzjpt.ReportError.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_isjy0y80.SalesReportPage?>()) {
      return (data != null ? _isjy0y80.SalesReportPage.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iz4ubkvd.CartLineInput?>()) {
      return (data != null ? _iz4ubkvd.CartLineInput.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ijl1sx2l.SaleCommand?>()) {
      return (data != null ? _ijl1sx2l.SaleCommand.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ifnqvt8d.SaleDetails?>()) {
      return (data != null ? _ifnqvt8d.SaleDetails.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ic40wqmn.SaleError?>()) {
      return (data != null ? _ic40wqmn.SaleError.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i9s78gud.SaleLine?>()) {
      return (data != null ? _i9s78gud.SaleLine.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ikzxpo5y.SaleLineDetails?>()) {
      return (data != null ? _ikzxpo5y.SaleLineDetails.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ih7tmk96.SalePage?>()) {
      return (data != null ? _ih7tmk96.SalePage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iqxvwq0q.SaleQuery?>()) {
      return (data != null ? _iqxvwq0q.SaleQuery.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ijc92h1g.SaleSummary?>()) {
      return (data != null ? _ijc92h1g.SaleSummary.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_im82x1wp.AccessDenied?>()) {
      return (data != null ? _im82x1wp.AccessDenied.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_ilkhvn4y.SessionContext?>()) {
      return (data != null ? _ilkhvn4y.SessionContext.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iwfw834j.AdjustmentCommand?>()) {
      return (data != null ? _iwfw834j.AdjustmentCommand.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_ibmqpqf8.MovementPage?>()) {
      return (data != null ? _ibmqpqf8.MovementPage.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i8gobowz.MovementQuery?>()) {
      return (data != null ? _i8gobowz.MovementQuery.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_i27mxcok.MovementResult?>()) {
      return (data != null ? _i27mxcok.MovementResult.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_iu46gsdm.MovementType?>()) {
      return (data != null ? _iu46gsdm.MovementType.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iu65y5ng.ReceiptCommand?>()) {
      return (data != null ? _iu65y5ng.ReceiptCommand.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_icgzzu3v.Sale?>()) {
      return (data != null ? _icgzzu3v.Sale.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_i46ztnyk.StockError?>()) {
      return (data != null ? _i46ztnyk.StockError.fromJson(data) : null) as T;
    }
    if (t == _is.getType<_iq6rmlux.StockMovement?>()) {
      return (data != null ? _iq6rmlux.StockMovement.fromJson(data) : null)
          as T;
    }
    if (t == _is.getType<_io6eoug6.Workspace?>()) {
      return (data != null ? _io6eoug6.Workspace.fromJson(data) : null) as T;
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
      } on _is.DeserializationTypeNotFoundException catch (_) {}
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
      _iu35fd1a.Membership => 'Membership',
      _iur1rrwm.MembershipRole => 'MembershipRole',
      _i8ctgxfn.Product => 'Product',
      _ih9kzjpt.ReportError => 'ReportError',
      _isjy0y80.SalesReportPage => 'SalesReportPage',
      _iz4ubkvd.CartLineInput => 'CartLineInput',
      _ijl1sx2l.SaleCommand => 'SaleCommand',
      _ifnqvt8d.SaleDetails => 'SaleDetails',
      _ic40wqmn.SaleError => 'SaleError',
      _i9s78gud.SaleLine => 'SaleLine',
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
      _icgzzu3v.Sale => 'Sale',
      _i46ztnyk.StockError => 'StockError',
      _iq6rmlux.StockMovement => 'StockMovement',
      _io6eoug6.Workspace => 'Workspace',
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
      case _iu35fd1a.Membership():
        return 'Membership';
      case _iur1rrwm.MembershipRole():
        return 'MembershipRole';
      case _i8ctgxfn.Product():
        return 'Product';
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
      case _i9s78gud.SaleLine():
        return 'SaleLine';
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
      case _icgzzu3v.Sale():
        return 'Sale';
      case _i46ztnyk.StockError():
        return 'StockError';
      case _iq6rmlux.StockMovement():
        return 'StockMovement';
      case _io6eoug6.Workspace():
        return 'Workspace';
    }
    className = _iais.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacs.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    className = _isp.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.') ? className : 'serverpod.$className';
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
    if (dataClassName == 'Membership') {
      return deserialize<_iu35fd1a.Membership>(data['data']);
    }
    if (dataClassName == 'MembershipRole') {
      return deserialize<_iur1rrwm.MembershipRole>(data['data']);
    }
    if (dataClassName == 'Product') {
      return deserialize<_i8ctgxfn.Product>(data['data']);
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
    if (dataClassName == 'SaleLine') {
      return deserialize<_i9s78gud.SaleLine>(data['data']);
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
    if (dataClassName == 'Sale') {
      return deserialize<_icgzzu3v.Sale>(data['data']);
    }
    if (dataClassName == 'StockError') {
      return deserialize<_i46ztnyk.StockError>(data['data']);
    }
    if (dataClassName == 'StockMovement') {
      return deserialize<_iq6rmlux.StockMovement>(data['data']);
    }
    if (dataClassName == 'Workspace') {
      return deserialize<_io6eoug6.Workspace>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iais.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacs.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    if (dataClassName.startsWith('serverpod.')) {
      return _isp.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(10),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iais.Protocol().registerHostProtocol('stockroom', this);
    _iacs.Protocol().registerHostProtocol('stockroom', this);
  }

  @override
  _is.Table? getTableForType(Type t) {
    {
      var table = _iais.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _iacs.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _isp.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _iu35fd1a.Membership:
        return _iu35fd1a.Membership.t;
      case _i8ctgxfn.Product:
        return _i8ctgxfn.Product.t;
      case _i9s78gud.SaleLine:
        return _i9s78gud.SaleLine.t;
      case _icgzzu3v.Sale:
        return _icgzzu3v.Sale.t;
      case _iq6rmlux.StockMovement:
        return _iq6rmlux.StockMovement.t;
      case _io6eoug6.Workspace:
        return _io6eoug6.Workspace.t;
    }
    return null;
  }

  @override
  List<_isp.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  List<_isp.TableDefinition> getOwnTableDefinitions() => _ownTableDefinitions;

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
      return _iais.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacs.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
