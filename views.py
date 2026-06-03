from rest_framework import viewsets, permissions, status
from rest_framework.decorators import action
from rest_framework.response import Response
from django.db.models import Sum, F
from .models import Product, Category, StockMovement, Store
from .serializers import ProductSerializer, CategorySerializer, StockMovementSerializer, StoreSerializer
from rest_framework.permissions import IsAuthenticated
from django.contrib.auth.models import User
from rest_framework_simplejwt.authentication import JWTAuthentication

class IsOwnerOrReadOnly(permissions.BasePermission):
    def has_object_permission(self, request, view, obj):
        # Les produits appartiennent à un store, le store a un owner
        if hasattr(obj, 'store'):
            return obj.store.owner == request.user
        elif hasattr(obj, 'owner'):
            return obj.owner == request.user
        return True

class StoreViewSet(viewsets.ModelViewSet):
    serializer_class = StoreSerializer
    permission_classes = [IsAuthenticated, IsOwnerOrReadOnly]

    def get_queryset(self):
        return Store.objects.filter(owner=self.request.user)

    def perform_create(self, serializer):
        serializer.save(owner=self.request.user)

class CategoryViewSet(viewsets.ModelViewSet):
    serializer_class = CategorySerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        store_id = self.request.query_params.get('store')
        if store_id:
            return Category.objects.filter(store_id=store_id, store__owner=self.request.user)
        return Category.objects.filter(store__owner=self.request.user)

class ProductViewSet(viewsets.ModelViewSet):
    serializer_class = ProductSerializer
    permission_classes = [IsAuthenticated, IsOwnerOrReadOnly]

    def get_queryset(self):
        # Filtrer par store si fourni en query param
        store_id = self.request.query_params.get('store')
        if store_id:
            return Product.objects.filter(store_id=store_id, store__owner=self.request.user)
        return Product.objects.filter(store__owner=self.request.user)

    def perform_create(self, serializer):
        store_id = self.request.data.get('store')
        store = Store.objects.get(id=store_id, owner=self.request.user)
        serializer.save(store=store)

    @action(detail=True, methods=['post'])
    def record_sale(self, request, pk=None):
        product = self.get_object()
        quantity = int(request.data.get('quantity', 0))
        if quantity <= 0:
            return Response({'error': 'Quantité invalide'}, status=status.HTTP_400_BAD_REQUEST)
        if quantity > product.quantity:
            return Response({'error': 'Stock insuffisant'}, status=status.HTTP_400_BAD_REQUEST)
        product.quantity -= quantity
        product.save()
        # Enregistrer le mouvement
        StockMovement.objects.create(
            product=product,
            movement_type='OUT',
            quantity=quantity,
            comment=request.data.get('comment', 'Vente'),
            user=request.user
        )
        return Response({'status': 'Vente enregistrée'})

    @action(detail=False, methods=['get'])
    def low_stock(self, request):
        products = self.get_queryset().filter(quantity__lte=F('alert_threshold'))
        serializer = self.get_serializer(products, many=True)
        return Response(serializer.data)

    @action(detail=False, methods=['get'])
    def dashboard_stats(self, request):
        products = self.get_queryset()
        total_products = products.count()
        total_value = sum(p.price * p.quantity for p in products)
        low_stock_count = products.filter(quantity__lte=F('alert_threshold')).count()
        # Top 5 des produits les plus vendus (sur base des mouvements)
        from django.db.models import Count
        top_sold = StockMovement.objects.filter(
            product__store__owner=request.user,
            movement_type='OUT'
        ).values('product__name').annotate(total=Sum('quantity')).order_by('-total')[:5]
        return Response({
            'total_products': total_products,
            'total_value': total_value,
            'low_stock_count': low_stock_count,
            'top_sold': top_sold,
        })

class StockMovementViewSet(viewsets.ReadOnlyModelViewSet):
    serializer_class = StockMovementSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return StockMovement.objects.filter(product__store__owner=self.request.user).order_by('-date')